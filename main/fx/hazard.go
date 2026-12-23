components {
  id: "script"
  component: "/main/fx/hazard.script"
}
embedded_components {
  id: "sprite"
  type: "sprite"
  data: "default_animation: \"fx_hazard_circle\"\n"
  "material: \"/builtins/materials/sprite.material\"\n"
  "textures {\n"
  "  sampler: \"texture_sampler\"\n"
  "  texture: \"/main/game.atlas\"\n"
  "}\n"
  ""
}
