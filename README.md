# Base de datos de transacciones de ventas (Oracle, PL/SQL)

Proyecto final de **Bases de Datos II**, Universidad de Caldas, Manizales, 2024. Trabajo académico en equipo de 2 personas.

A partir de un archivo plano con los movimientos de una comercializadora de productos avícolas
(caso académico "RicoPollo"), se cargaron los datos en Oracle, se limpiaron y se construyó la lógica
de base de datos en PL/SQL, con reportes en Oracle APEX.

El alcance pedido está en el [enunciado del curso](docs/enunciado.pdf), material del docente de la asignatura.

## Qué se hizo

- **Carga:** 524.794 registros con SQL\*Loader, sin registros rechazados en la carga final
  ([log](carga/transacciones.log)).
- **Limpieza:** corrección de palabras dañadas por codificación (ñ y tildes), con un avance aproximado del 80 % en las columnas afectadas.
- **Modelo:** catálogo de productos, históricos de nombres y precios, y detección de inconsistencias.
- **PL/SQL:** paquete `PkgChicken24` con procedimientos y funciones.
- **Triggers:** consecutivos, auditoría, estadísticas de ventas y devoluciones, restricciones,
  alerta por correo y bloqueo de usuario.
- **Reportes:** aplicación en Oracle APEX con reportes interactivos y exportación a PDF sobre 5.000 registros.

![Modelo relacional](docs/modelo_relacional.png)

## Estructura

```
sql/     01_esquema.sql, 02_paquete_y_triggers.sql
carga/   control y log de SQL*Loader
docs/    enunciado, informe final, diccionario de datos y modelo relacional
```

## Uso

Requiere Oracle Database (se desarrolló sobre 11g XE) y SQL Developer.
El archivo de datos **no está incluido**.

1. Crear tablespace y usuario (pasos en el [informe](docs/informe_final.pdf)).
2. Crear la tabla `TRANSACCIONES` y cargar los datos con `sqlldr control=carga/transacciones.ctl`.
3. Ejecutar por bloques las sentencias de `sql/`. Los archivos son el material de trabajo del curso,
   no un instalador de un solo paso: `01_esquema.sql` declara llaves foráneas antes de crear la tabla referenciada.
4. Para la alerta por correo, reemplazar `<SMTP_USER>`, `<SMTP_PASSWORD>` y las direcciones de ejemplo.

## Limitaciones

- La restricción de operaciones DML mediante un procedimiento no se implementó.
- La función de informe por producto pide el código al compilar el paquete, no en cada ejecución.
- La limpieza de texto quedó incompleta.

## Nota sobre esta publicación

Las credenciales, direcciones de correo y rutas locales se ocultaron o reemplazaron antes de publicar.
