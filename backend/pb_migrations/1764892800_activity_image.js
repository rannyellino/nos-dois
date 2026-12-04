/// <reference path="../pb_data/types.d.ts" />

// Foto opcional de cada atividade do catálogo (cartão da tela "Hoje"). É foto de catálogo, igual para todos os
// casais e sem dado de ninguém: por isso não é protegida, ao contrário das fotos do casal.
migrate((app) => {
  const activities = app.findCollectionByNameOrId("activities");
  activities.fields.add(new FileField({
    name: "image",
    maxSelect: 1,
    maxSize: 300 * 1024,
    mimeTypes: ["image/jpeg", "image/webp", "image/png"],
    thumbs: ["800x0"],
    protected: false,
  }));
  app.save(activities);
}, (app) => {
  const activities = app.findCollectionByNameOrId("activities");
  activities.fields.removeByName("image");
  app.save(activities);
});
