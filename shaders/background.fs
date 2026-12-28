#version 330

in vec2 fragTexCoord;
out vec4 finalColor;
uniform vec4 upper;
uniform vec4 lower;

void main() {
    finalColor = mix(lower, upper, fragTexCoord.y);
}
