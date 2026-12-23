components {
  id: "script"
  component: "/main/fx/lightning_fx.script"
}
embedded_components {
  id: "sprite"
  type: "sprite"
  data: "default_animation: \"fx_lightning_bolt\"\n"
  "material: \"/builtins/materials/sprite.material\"\n"
  "textures {\n"
  "  sampler: \"texture_sampler\"\n"
  "  texture: \"/main/game.atlas\"\n"
  "}\n"
  ""
}
