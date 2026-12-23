components {
  id: "script"
  component: "/main/fx/ambient_particle.script"
}
embedded_components {
  id: "sprite"
  type: "sprite"
  data: "default_animation: \"fx_dot\"\n"
  "material: \"/builtins/materials/sprite.material\"\n"
  "textures {\n"
  "  sampler: \"texture_sampler\"\n"
  "  texture: \"/main/game.atlas\"\n"
  "}\n"
  ""
}
