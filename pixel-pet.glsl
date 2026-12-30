// Two 12x8 pixel cats running back and forth, jumping over each other

const float SCALE    = 3.0;    // screen pixels per sprite pixel
const float GAIN     = 1.5;    // cat pixels travelled per cursor pixel
const float STEP_T   = 0.12;   // seconds each keystroke's stride lasts
const float MAX_STEP = 60.0;   // longest glide; bigger cursor jumps skip ahead
const float BASE_Y   = 6.0;
const vec2  SPRITE   = vec2(12.0, 8.0) * SCALE;
const float JUMP_H   = SPRITE.y + 10.0;
const float JUMP_R   = SPRITE.x * 2.2;

// Rows run from y = 0 (paws) to y = 7 (ears). Bit 11 is the leftmost pixel.
const int ROWS[16] = int[16](
    // frame 0: legs extended
    0x403, 0x206, 0x1FC, 0x3FE, 0x67E, 0x41B, 0x01E, 0x014,
    // frame 1: legs tucked
    0x048, 0x090, 0x1FC, 0x3FE, 0x47E, 0x81B, 0x01E, 0x014
);

bool catPixel(vec2 fragCoord, vec2 pos, int frame, bool facesRight) {
    ivec2 p = ivec2(floor((fragCoord - pos) / SCALE));
    if (p.x < 0 || p.x >= 12 || p.y < 0 || p.y >= 8) return false;

    int bit = facesRight ? 11 - p.x : p.x;
    return ((ROWS[frame * 8 + p.y] >> bit) & 1) == 1;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);

    // Skip all the cat maths for pixels above the strip they can reach
    if (fragCoord.y < BASE_Y || fragCoord.y >= BASE_Y + JUMP_H + SPRITE.y) return;

    float runway = max(iResolution.x - SPRITE.x, 1.0);

    // Glide from the previous cursor position to the current one, then stop
    float t = clamp((iTime - iTimeCursorChange) / STEP_T, 0.0, 1.0);
    float delta = (iCurrentCursor.x - iPreviousCursor.x) * GAIN;
    float dist = iCurrentCursor.x * GAIN - clamp(delta, -MAX_STEP, MAX_STEP) * (1.0 - t);
    //float dist = iTime * 140.0;
    float progress = mod(dist, runway);
    bool returning = mod(floor(dist / runway), 2.0) == 1.0;

    float x1 = returning ? runway - progress : progress;
    float x2 = runway - x1;

    // Parabolic jump, always finished before either cat reaches a wall
    float radius = min(JUMP_R, runway * 0.9);
    float d = min(abs(x1 - x2) / radius, 1.0);
    float jump = JUMP_H * (1.0 - d * d);

    // One full stride per cursor move; the same resting pose in between
    bool moving = t < 0.5 && iCurrentCursor.x != iPreviousCursor.x;
    int stride = moving ? 1 : 0;
    //int stride = int(mod(floor(dist / 18.0), 2.0));   // new pose every 18 px
    int frame1 = stride;
    int frame2 = 1 - stride;

    // One-sprite-pixel bounce on the extended frame
    float y1 = BASE_Y + (frame1 == 0 ? SCALE : 0.0);
    float y2 = BASE_Y + (frame2 == 0 ? SCALE : 0.0);

    // The cats take turns jumping; the jumper stays stretched out in the air
    if (jump > 0.0) {
        if (returning) {
            frame2 = 0;
            y2 = max(y2, BASE_Y + jump);
        } else {
            frame1 = 0;
            y1 = max(y1, BASE_Y + jump);
        }
    }

    if (catPixel(fragCoord, vec2(x1, y1), frame1, !returning)) {
        fragColor = vec4(1.0, 0.62, 0.25, 1.0);   // orange tabby
    } else if (catPixel(fragCoord, vec2(x2, y2), frame2, returning)) {
        fragColor = vec4(0.45, 0.85, 1.0, 1.0);   // cyan cat
    }
}
