package utility

import la "core:math/linalg"

vec2 :: la.Vector2f32
vec2i :: [2]i32
vec3 :: la.Vector3f32
vec3i :: [3]i32
vec4 :: la.Vector4f32
quat :: la.Quaternionf32
mat4 :: la.Matrix4f32

Rect :: struct {
  x: i32,
  y: i32,
  w: i32,
  h: i32,
}

Rectf :: struct {
  x, y, w, h: f32,
}

Color :: struct {
  r, g, b, a: f32,
}

// Premade Colors
COLOR_White := Color {r = 1.0, g = 1.0, b = 1.0, a = 1.0}
COLOR_WhiteSmoke := Color {r = 0.96, g = 0.96, b = 0.96, a = 1.0}
COLOR_LightGray := Color {r = 0.75, g = 0.75, b = 0.75, a = 1.0}
COLOR_Gray := Color {r = 0.5, g = 0.5, b = 0.5, a = 1.0}
COLOR_DarkGray := Color {r = 0.25, g = 0.25, b = 0.25, a = 1.0}
COLOR_DimGray := Color {r = 0.17, g = 0.17, b = 0.17, a = 1.0}
COLOR_Black := Color {r = 0.0, g = 0.0, b = 0.0, a = 1.0}
COLOR_Red := Color {r = 1.0, g = 0.0, b = 0.0, a = 1.0}
COLOR_Green := Color {r = 0.0, g = 1.0, b = 0.0, a = 1.0}
COLOR_Blue := Color {r = 0.0, g = 0.0, b = 1.0, a = 1.0}
COLOR_Yellow := Color {r = 1.0, g = 1.0, b = 0.0, a = 1.0}
COLOR_Magenta := Color {r = 1.0, g = 0.0, b = 1.0, a = 1.0}
COLOR_Cyan := Color {r = 0.0, g = 1.0, b = 1.0, a = 1.0}
COLOR_Transparent := Color {r = 0.0, g = 0.0, b = 0.0, a = 0.0}

COLOR_Azure := Color {r = 0.0, g = 0.5, b = 1.0, a = 1.0}
COLOR_Bisque := Color {r = 1.0, g = 0.89, b = 0.77, a = 1.0}
COLOR_BlanchedAlmond := Color {r = 1.0, g = 0.92, b = 0.8, a = 1.0}
COLOR_Cornsilk := Color {r = 1.0, g = 0.97, b = 0.86, a = 1.0}
COLOR_Orange := Color {r = 1.0, g = 0.5, b = 0.0, a = 1.0}
COLOR_Purple := Color {r = 0.5, g = 0.0, b = 0.5, a = 1.0}
COLOR_Brown := Color {r = 0.6, g = 0.4, b = 0.2, a = 1.0}
COLOR_Lime := Color {r = 0.0, g = 1.0, b = 0.0, a = 1.0}
COLOR_Pink := Color {r = 1.0, g = 0.0, b = 1.0, a = 1.0}
COLOR_Gold := Color {r = 1.0, g = 0.8, b = 0.0, a = 1.0}
COLOR_SkyBlue := Color {r = 0.0, g = 0.8, b = 1.0, a = 1.0}
COLOR_Violet := Color {r = 0.5, g = 0.0, b = 1.0, a = 1.0}
COLOR_Beige := Color {r = 0.96, g = 0.96, b = 0.86, a = 1.0}
COLOR_Mint := Color {r = 0.0, g = 1.0, b = 0.5, a = 1.0}
COLOR_Chocolate := Color {r = 0.82, g = 0.41, b = 0.12, a = 1.0}
COLOR_Coral := Color {r = 1.0, g = 0.5, b = 0.31, a = 1.0}
COLOR_Lavender := Color {r = 0.9, g = 0.9, b = 0.98, a = 1.0}
COLOR_Maroon := Color {r = 0.5, g = 0.0, b = 0.0, a = 1.0}
COLOR_Rose := Color {r = 1.0, g = 0.0, b = 0.5, a = 1.0}
COLOR_Tan := Color {r = 0.9, g = 0.6, b = 0.4, a = 1.0}
COLOR_Khaki := Color {r = 0.94, g = 0.9, b = 0.55, a = 1.0}
COLOR_Peach := Color {r = 1.0, g = 0.85, b = 0.73, a = 1.0}
COLOR_Eggshell := Color {r = 0.94, g = 0.9, b = 0.81, a = 1.0}
COLOR_Honeydew := Color {r = 0.94, g = 1.0, b = 0.94, a = 1.0}
COLOR_LavenderBlush := Color {r = 1.0, g = 0.94, b = 0.96, a = 1.0}
COLOR_LemonChiffon := Color {r = 1.0, g = 0.98, b = 0.8, a = 1.0}
COLOR_Linen := Color {r = 0.98, g = 0.94, b = 0.9, a = 1.0}
COLOR_MintCream := Color {r = 0.96, g = 1.0, b = 0.98, a = 1.0}
COLOR_MistyRose := Color {r = 1.0, g = 0.89, b = 0.88, a = 1.0}
COLOR_Moccasin := Color {r = 1.0, g = 0.89, b = 0.71, a = 1.0}
COLOR_NavajoWhite := Color {r = 1.0, g = 0.87, b = 0.68, a = 1.0}
COLOR_OldLace := Color {r = 0.99, g = 0.96, b = 0.9, a = 1.0}
COLOR_PapayaWhip := Color {r = 1.0, g = 0.94, b = 0.84, a = 1.0}
COLOR_PeachPuff := Color {r = 1.0, g = 0.85, b = 0.73, a = 1.0}
COLOR_SeaShell := Color {r = 1.0, g = 0.96, b = 0.93, a = 1.0}
COLOR_Snow := Color {r = 1.0, g = 0.98, b = 0.98, a = 1.0}
COLOR_Thistle := Color {r = 0.85, g = 0.75, b = 0.85, a = 1.0}
COLOR_Turquoise := Color {r = 0.25, g = 0.88, b = 0.82, a = 1.0}
COLOR_Wheat := Color {r = 0.96, g = 0.87, b = 0.7, a = 1.0}
COLOR_YellowGreen := Color {r = 0.6, g = 0.8, b = 0.2, a = 1.0}
COLOR_DarkBlue := Color {r = 0.0, g = 0.0, b = 0.55, a = 1.0}
COLOR_DarkCyan := Color {r = 0.0, g = 0.55, b = 0.55, a = 1.0}
COLOR_DarkGoldenrod := Color {r = 0.72, g = 0.53, b = 0.04, a = 1.0}
COLOR_DarkGreen := Color {r = 0.0, g = 0.39, b = 0.0, a = 1.0}
COLOR_DarkKhaki := Color {r = 0.74, g = 0.72, b = 0.42, a = 1.0}
COLOR_DarkMagenta := Color {r = 0.55, g = 0.0, b = 0.55, a = 1.0}
COLOR_DarkOliveGreen := Color {r = 0.33, g = 0.42, b = 0.18, a = 1.0}
COLOR_DarkOrange := Color {r = 1.0, g = 0.55, b = 0.0, a = 1.0}
COLOR_DarkOrchid := Color {r = 0.6, g = 0.2, b = 0.8, a = 1.0}
COLOR_DarkRed := Color {r = 0.55, g = 0.0, b = 0.0, a = 1.0}
COLOR_DarkSalmon := Color {r = 0.91, g = 0.59, b = 0.48, a = 1.0}
COLOR_DarkSeaGreen := Color {r = 0.56, g = 0.74, b = 0.56, a = 1.0}
COLOR_DarkSlateBlue := Color {r = 0.28, g = 0.24, b = 0.55, a = 1.0}
COLOR_DarkSlateGray := Color {r = 0.18, g = 0.31, b = 0.31, a = 1.0}

