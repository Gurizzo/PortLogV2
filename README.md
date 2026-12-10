# PortLogV2

Aplicación web para gestionar las importaciones de un depósito portuario: clientes, productos, ingreso de mercadería y registro de salidas. Los datos se guardan en SQL Server mediante **Entity Framework**.

## Demo

Las dos versiones hacen el mismo recorrido con datos inventados: login, lista de productos, lista de importaciones, filtro por RUT y registro de la salida de una importación.

### Sin IA

El código tal como lo hice en 2020 (rama [`codigo-sin-ia-legacy`](https://github.com/Gurizzo/PortLogV2/tree/codigo-sin-ia-legacy)).

![Demo de la versión sin IA](docs/demo-sin-ia.gif)

Descarga: [Release "Versión original (sin IA)"](https://github.com/Gurizzo/PortLogV2/releases/tag/sin-ia), con `PortLogV2-sin-ia.zip`.

### Con IA

La versión actual de `master`, con las dependencias actualizadas con IA (ver [Código original (sin IA)](#código-original-sin-ia)).

![Demo de la versión con IA](docs/demo.gif)

Descarga: [Release v1.0.0](https://github.com/Gurizzo/PortLogV2/releases/tag/v1.0.0), con `PortLogV2-con-ia.zip`.

Cada `.zip` trae el sitio MVC (`web/`) y la Web API (`api/`) compilados, el script de datos `seed.sql` y un `LEEME.txt` con los pasos. Se prueba con IIS Express y SQL Server LocalDB, sin Visual Studio.

## Qué es y en qué contexto se hizo

Es un **proyecto obligatorio de la Universidad ORT Uruguay**, desarrollado entre mayo y agosto de **2020** (primer commit: 25/05/2020; último: 11/08/2020). La historia de git no registra el nombre de la materia.

Es la segunda versión de [PortLog](https://github.com/Gurizzo/PortLog), la primera entrega del mismo obligatorio, que accedía a la base con ADO.NET. En esta versión el acceso a datos pasa a Entity Framework y se agrega una Web API que la aplicación MVC consume por HTTP.

Qué se puede hacer:
- **Login** con cédula y contraseña. Hay dos roles: `Admin` y `Almacen`.
- **Precarga de datos**: carga usuarios, clientes, productos e importaciones desde archivos de texto.
- **Listado de productos** con su cliente (RUT y nombre) y su peso.
- **Búsqueda de importaciones** por fecha de salida prevista, RUT del cliente, código o nombre del producto.
- **Registro de salida** de una importación con la matrícula del camión y la cédula del encargado. Lo hace el rol `Almacen`.

## Temas que trabaja

| Tema | Dónde se ve |
|---|---|
| Arquitectura en capas (dominio, acceso a datos, presentación y servicio) | Los cuatro proyectos de [`PortLogV2.sln`](PortLogV2.sln) |
| Entity Framework 6 **Code First**: `DbContext`, `DbSet`, la base se crea a partir de las clases | [`Repositorio/PortLogContext.cs`](Repositorio/PortLogContext.cs) |
| Mapeo con Data Annotations (`[Table]`, `[Key]`) y propiedades de navegación `virtual` (carga diferida) | [`Dominio/Clases/`](Dominio/Clases) (`Importacion` → `Producto` → `Cliente`) |
| Patrón repositorio con una interfaz genérica `IRepositorio<T>` | [`Dominio/Interfaz/IRepositorio.cs`](Dominio/Interfaz/IRepositorio.cs) y las clases `Repositorio*` de [`Repositorio/`](Repositorio) |
| Consultas LINQ con expresiones lambda: `Where`, `Any`, `Find`, `Include` (carga anticipada) | [`Repositorio/RepositorioImportacion.cs`](Repositorio/RepositorioImportacion.cs) (búsquedas `BuscarPor*`) y [`Repositorio/RepositorioUsuario.cs`](Repositorio/RepositorioUsuario.cs) (`Login`) |
| Validaciones de negocio en el dominio (método `Validar()`, expresiones regulares para cédula y contraseña) | [`Dominio/Clases/Usuario.cs`](Dominio/Clases/Usuario.cs), `Producto.cs`, `Importacion.cs`, `Cliente.cs` |
| ASP.NET **MVC 5**: controladores, vistas Razor, rutas y bundles | [`PortLogV2/Controllers/`](PortLogV2/Controllers), [`PortLogV2/Views/`](PortLogV2/Views), [`PortLogV2/App_Start/`](PortLogV2/App_Start) |
| ViewModels con Data Annotations (`[Required]`, `[Display]`, `[DisplayFormat]`) y validación del lado cliente con jQuery Validation | [`PortLogV2/ViewModel/`](PortLogV2/ViewModel) y [`PortLogV2/Views/Usuarios/Login.cshtml`](PortLogV2/Views/Usuarios/Login.cshtml) |
| Login y control de acceso por rol con `Session` | [`PortLogV2/Controllers/UsuariosController.cs`](PortLogV2/Controllers/UsuariosController.cs) y los chequeos de `Session["Rol"]` en los demás controladores |
| ASP.NET **Web API 2**: `ApiController`, `IHttpActionResult`, enrutamiento por atributos, `GET` y `PUT`, DTO propio | [`ApiPortLogV2/Controllers/ImportacionesController.cs`](ApiPortLogV2/Controllers/ImportacionesController.cs) y [`ApiPortLogV2/Models/ImportacionesVM.cs`](ApiPortLogV2/Models/ImportacionesVM.cs) |
| Consumo de la Web API desde MVC con `HttpClient` y JSON (`GetAsync`, `PutAsJsonAsync`, `ReadAsAsync`) | [`PortLogV2/Controllers/ImportacionesController.cs`](PortLogV2/Controllers/ImportacionesController.cs) |
| Lectura de archivos de texto para precargar datos (`StreamReader`, separador `#`) | `PreCarga()` en [`Repositorio/RepositorioUsuario.cs`](Repositorio/RepositorioUsuario.cs) y los archivos de [`PortLogV2/Carga/`](PortLogV2/Carga) |
| Mensajes al usuario con `TempData` y listas desplegables con `SelectListItem` | [`PortLogV2/Controllers/ImportacionesController.cs`](PortLogV2/Controllers/ImportacionesController.cs) |

## Stack y estructura

- C# sobre **.NET Framework 4.6.1**
- ASP.NET MVC 5.2 y ASP.NET Web API 2 (5.2)
- Entity Framework 6.4 con SQL Server Express
- Bootstrap 3, jQuery y jQuery Validation

| Proyecto | Tipo | Qué contiene |
|---|---|---|
| [`Dominio`](Dominio) | Biblioteca de clases | Entidades (`Usuario`, `Cliente`, `Producto`, `Importacion`) con sus validaciones e interfaz `IRepositorio<T>` |
| [`Repositorio`](Repositorio) | Biblioteca de clases | `PortLogContext` (EF) y un repositorio por entidad. También hace la precarga |
| [`ApiPortLogV2`](ApiPortLogV2) | ASP.NET Web API | Servicio REST de importaciones: listar, buscar con filtro, traer por id y registrar salida |
| [`PortLogV2`](PortLogV2) | ASP.NET MVC | Sitio web: login, productos y búsqueda o salida de importaciones (estas dos últimas a través de la API) |

## Cómo correrla hoy

Requisitos:
- Windows con **Visual Studio 2022** (o 2019), la carga de trabajo "Desarrollo web y ASP.NET" e **IIS Express**.
- **.NET Framework 4.6.1 Developer Pack** (paquete de destino). Si no está, Visual Studio avisa al compilar.
- **SQL Server Express** con una instancia llamada `SQLEXPRESS` y autenticación de Windows.

Pasos:
1. Clonar el repo y abrir `PortLogV2.sln`. Al compilar se restauran los paquetes NuGet.
2. En las propiedades de la solución, elegir **Varios proyectos de inicio** y marcar `ApiPortLogV2` y `PortLogV2`. La web llama a la API en `http://localhost:58963`; esa dirección está fija en `PortLogV2/Controllers/ImportacionesController.cs`.
3. Ejecutar. La primera vez que se usa la base, Entity Framework la crea a partir de las clases del dominio. Usa la cadena de conexión `con` del `Web.config`, que apunta a la instancia local `SQLEXPRESS`.
4. Abrir `http://localhost:62844/Usuarios/Precarga` para cargar los datos de prueba de `PortLogV2/Carga/`. Los datos son ficticios.
5. Ir a `http://localhost:62844/Usuarios/Login` y entrar con un usuario de `PortLogV2/Carga/Usuario.txt`. El formato es `cédula#contraseña#rol`.

### Con SQL Server LocalDB y datos de demo

Es la forma más simple de probarla si no tenés SQL Server Express. Con esto se grabaron las demos:
1. En la copia local, reemplazar el bloque `<connectionStrings>` de `PortLogV2/Web.config` y de `ApiPortLogV2/Web.config` por el de [`docs/demo-db/connectionStrings.ejemplo.config`](docs/demo-db/connectionStrings.ejemplo.config). Apunta a `(localdb)\MSSQLLocalDB`, sin contraseñas. No hay que commitear ese cambio.
2. Ejecutar los dos proyectos y abrir `http://localhost:58963/api/Importaciones` una vez. Entity Framework crea la base `PortLogV2Demo`.
3. Cargar los datos inventados de [`docs/demo-db/seed.sql`](docs/demo-db/seed.sql):
   ```powershell
   sqlcmd -S "(localdb)\MSSQLLocalDB" -d PortLogV2Demo -f 65001 -i docs\demo-db\seed.sql
   ```
4. Entrar en `http://localhost:62844/Usuarios/Login` con el usuario de prueba que figura al principio del script (rol `Almacen`).

Limitaciones conocidas (es un trabajo de facultad de 2020 y se deja como estaba):
- Sin SQL Server Express o LocalDB no funcionan el login ni ninguna pantalla con datos; solo se ven el formulario de login y su validación.
- No hay `HomeController`, así que la raíz `/` responde 404. Se entra por `/Usuarios/Login`.
- `Carga/Importaciones.txt` está vacío, por lo que la precarga no crea importaciones.
- Las contraseñas se guardan en texto plano y la sesión se maneja a mano con `Session`. No sirve como ejemplo de seguridad para producción.
- La web llama a la API de forma sincrónica (`.Result`) y con la URL fija en el código.
- No tiene pruebas automatizadas.

## Relación con PortLog

[PortLog](https://github.com/Gurizzo/PortLog) es la **primera entrega** del mismo obligatorio (2020), con el acceso a datos hecho en **ADO.NET**. PortLogV2 es la **segunda entrega**: pasa la persistencia a **Entity Framework Code First** y agrega la **Web API** que consume el sitio MVC.

## Código original (sin IA)

La rama [`codigo-sin-ia-legacy`](https://github.com/Gurizzo/PortLogV2/tree/codigo-sin-ia-legacy) conserva el código **tal como lo escribí en 2020, sin ayuda de IA**. Apunta al commit `9faf527`, el último hecho a mano.

La rama por defecto (`master`) tiene cambios hechos **con IA (Claude Code) desde el 10/12/2026**:
- Actualización de dependencias para cerrar las alertas de seguridad de Dependabot: bootstrap 3.3.7 → 3.4.1, jQuery 3.3.1 → 3.7.1, jQuery.Validation 1.17.0 → 1.21.0 y Newtonsoft.Json 11.0.1 → 13.0.4. La lógica de la app no cambió.
- Este README.

Para ver solo los cambios hechos con IA: [comparar `codigo-sin-ia-legacy` con `master`](https://github.com/Gurizzo/PortLogV2/compare/codigo-sin-ia-legacy...master).
