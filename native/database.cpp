#include "modules.hpp"

#ifndef _WIN32
#include <sol/sol.hpp>

#include <dlfcn.h>
#include <poll.h>

#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

struct pg_conn;
struct pg_result;

namespace {
// The stable part of the libpq interface. The library is loaded at run time, so a server without a database needs
// neither the headers nor the package.
class Library {
    void* handle{};

    template <class Function>
    void load(Function*& target, const char* name) {
        target = reinterpret_cast<Function*>(dlsym(handle, name));
        if (!target) throw std::runtime_error(std::string("libpq lacks ") + name);
    }

  public:
    enum Polling { failed, reading, writing, connected };
    enum Status { command = 1, tuples = 2 };

    pg_conn* (*connectStart)(const char*){};
    int (*connectPoll)(pg_conn*){};
    int (*status)(const pg_conn*){};
    int (*socket)(const pg_conn*){};
    int (*setNonBlocking)(pg_conn*, int){};
    int (*sendQuery)(pg_conn*, const char*){};
    int (*sendQueryParams)(pg_conn*, const char*, int, const unsigned*, const char* const*, const int*, const int*,
                           int){};
    int (*flush)(pg_conn*){};
    int (*consume)(pg_conn*){};
    int (*busy)(pg_conn*){};
    pg_result* (*result)(pg_conn*){};
    int (*resultStatus)(const pg_result*){};
    char* (*resultError)(const pg_result*){};
    char* (*connectionError)(const pg_conn*){};
    int (*rows)(const pg_result*){};
    int (*columns)(const pg_result*){};
    char* (*value)(const pg_result*, int, int){};
    void (*clear)(pg_result*){};
    void (*finish)(pg_conn*){};

    Library() {
        for (const auto* name : {"libpq.so.5", "libpq.5.dylib", "/opt/homebrew/lib/libpq.5.dylib"}) {
            if ((handle = dlopen(name, RTLD_NOW | RTLD_LOCAL))) break;
        }
        if (!handle) throw std::runtime_error("RPC_DATABASE needs the PostgreSQL client library libpq 5");
        load(connectStart, "PQconnectStart");
        load(connectPoll, "PQconnectPoll");
        load(status, "PQstatus");
        load(socket, "PQsocket");
        load(setNonBlocking, "PQsetnonblocking");
        load(sendQuery, "PQsendQuery");
        load(sendQueryParams, "PQsendQueryParams");
        load(flush, "PQflush");
        load(consume, "PQconsumeInput");
        load(busy, "PQisBusy");
        load(result, "PQgetResult");
        load(resultStatus, "PQresultStatus");
        load(resultError, "PQresultErrorMessage");
        load(connectionError, "PQerrorMessage");
        load(rows, "PQntuples");
        load(columns, "PQnfields");
        load(value, "PQgetvalue");
        load(clear, "PQclear");
        load(finish, "PQfinish");
    }
};

const Library& pq() {
    static const Library library;
    return library;
}

// One connection with one statement at a time. No call waits for the network.
class Database {
    std::string address, issue;
    pg_conn* connection{};
    int step{Library::writing};
    std::vector<std::vector<std::string>> table;
    std::string refusal;

    bool lost() const { return !connection || pq().status(connection) == 1; }

    bool socketReady(short events) const {
        pollfd entry{pq().socket(connection), events, 0};
        return ::poll(&entry, 1, 0) > 0;
    }

    void collect(pg_result* result) {
        const auto status = pq().resultStatus(result);
        if (status == Library::tuples) {
            table.assign(static_cast<size_t>(pq().rows(result)), {});
            for (int row = 0; row < pq().rows(result); ++row)
                for (int column = 0; column < pq().columns(result); ++column)
                    table[static_cast<size_t>(row)].emplace_back(pq().value(result, row, column));
        } else if (status != Library::command && refusal.empty()) {
            refusal = pq().resultError(result);
        }
        pq().clear(result);
    }

  public:
    explicit Database(std::string address) : address(std::move(address)) { pq(); }
    Database(const Database&) = delete;
    Database& operator=(const Database&) = delete;
    ~Database() { reset(); }

    void reset() {
        if (connection) pq().finish(connection);
        connection = nullptr;
    }

    // Advance the handshake: "pending" until the server answers, then "ready" or "offline".
    std::string open() {
        if (!connection) {
            connection = pq().connectStart(address.c_str());
            step = Library::writing;
        }
        if (step == Library::connected && !lost()) return "ready";
        if (!lost() && !socketReady(step == Library::reading ? POLLIN : POLLOUT)) return "pending";
        if (!lost()) step = pq().connectPoll(connection);
        if (lost() || step == Library::failed) {
            issue = connection ? pq().connectionError(connection) : "Out of memory";
            reset();
            return "offline";
        }
        if (step != Library::connected) return "pending";
        pq().setNonBlocking(connection, 1);
        return "ready";
    }

    // Without parameters the text may hold several statements, which then succeed or fail together.
    bool send(const std::string& sql, const std::vector<std::string>& parameters) {
        table.clear();
        refusal.clear();
        if (lost()) return false;
        if (parameters.empty()) return pq().sendQuery(connection, sql.c_str()) == 1;
        std::vector<const char*> values;
        for (const auto& parameter : parameters) values.push_back(parameter.c_str());
        return pq().sendQueryParams(connection, sql.c_str(), static_cast<int>(values.size()), nullptr, values.data(),
                                    nullptr, nullptr, 0) == 1;
    }

    // "pending" while the statement runs, then "done", "refused" by the database or "offline" with unknown outcome.
    std::string poll() {
        if (lost() || pq().flush(connection) < 0 || pq().consume(connection) == 0) {
            issue = connection ? pq().connectionError(connection) : "Connection closed";
            reset();
            return "offline";
        }
        while (!pq().busy(connection)) {
            auto* result = pq().result(connection);
            if (!result) return refusal.empty() ? "done" : "refused";
            collect(result);
        }
        return "pending";
    }

    std::string error() const { return refusal.empty() ? issue : refusal; }
    sol::nested<std::vector<std::vector<std::string>>> rows() const { return sol::as_nested(table); }
};
} // namespace

void rpc::bindDatabase(sol::state& lua) {
    sol::table net = lua["net"];
    net.new_usertype<Database>("Database", sol::no_constructor, "open", &Database::open, "send",
                              [](Database& database, const std::string& sql, sol::table parameters) {
                                  return database.send(sql, parameters.as<std::vector<std::string>>());
                              },
                              "poll", &Database::poll, "rows", &Database::rows, "error", &Database::error, "reset",
                              &Database::reset);
    net.set_function("database", [](const std::string& address) { return std::make_unique<Database>(address); });
}
#else
void rpc::bindDatabase(sol::state&) {}
#endif
