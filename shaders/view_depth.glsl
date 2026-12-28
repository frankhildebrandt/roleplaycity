// Recover the distance along the view axis from the reversed depth of the scene.
float viewDepth(float raw, float near, float shift) {
    return near / (raw + shift);
}
