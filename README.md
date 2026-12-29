# Pagos Paraguay

Web para quienes integran Bancard y Pagopar: manifiesto, librerías, tips y pruebas. Proyecto independiente, sin relación con esas empresas.

El contenido está en `data/*.yml`. Para generar la web en `_site/`, sin instalar gemas:

```sh
ruby site/build.rb               # web completa, con llms.txt
ruby site/build.rb --una-pagina  # un solo index.html, para vistas previas
```

Para sumar una librería, agregá una entrada en `data/librerias.yml` con el enlace y la fecha de su última versión. Citá la fuente de cualquier dato nuevo sobre una API. No publiques claves, tarjetas de prueba ni datos que una empresa entrega solo a sus comercios.
