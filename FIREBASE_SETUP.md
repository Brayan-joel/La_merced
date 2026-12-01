# Configuración de Firebase

## Conectar Android

Desde PowerShell, en la carpeta del proyecto:

```powershell
firebase login --reauth
flutterfire configure --project=archivo-predial-la-merced --platforms=android
```

El segundo comando registra la app Android en Firebase y genera
`lib/firebase_options.dart`. No compartas contraseñas, tokens ni archivos de
cuenta de servicio.

La app ya inicializa Firebase desde `lib/main.dart` con las opciones generadas.
Este proyecto está configurado para Android; vuelve a ejecutar
`flutterfire configure --project=archivo-predial-la-merced --platforms=android`
si cambias de proyecto o necesitas renovar esa configuración.

## Activar servicios

En Firebase Console:

1. En **Authentication → Sign-in method**, habilita **Correo electrónico /
   Contraseña**.
2. Crea una base de datos en **Firestore Database**.
3. En Authentication, registra primero la cuenta que será administradora.
4. Copia su UID y crea en Firestore el documento `usuarios/{UID}` con estos
   campos. El ID del documento debe ser exactamente igual al UID de
   Authentication:

```text
nombre: "Administrador"
uid: UID de Authentication
correo: correo de la cuenta
username: "admin"
cedula: ""
motivo: "Cuenta administradora inicial"
rol: "administrador"
aprobado: true
estado: "ACTIVO"
expedientes_autorizados: ["*"]
creado_por: "BOOTSTRAP_INICIAL"
actualizado_en: timestamp
```

Esta primera asignación se hace desde Firebase Console porque aún no existe un
administrador de la aplicación que pueda aprobar cuentas.

## Reglas y registros

Las reglas de Firestore del proyecto están en `firestore.rules`. Revísalas y
publícalas desde la carpeta del proyecto cuando confirmes el proyecto Firebase:

```powershell
firebase deploy --only firestore:rules --project=archivo-predial-la-merced
```

La app permite el ingreso con correo y contraseña. El usuario de registro se
guarda como identificador único, pero no sustituye al correo para iniciar
sesión. Las cuentas nuevas quedan pendientes con rol **Usuario** (`usuario`). Un
administrador puede aprobarlas y asignar **Usuario**, **Editor** o
**Administrador**. Los editores pueden crear y modificar adjudicatarios.

Después de aprobar el primer administrador, abre el panel de administración y
pulsa **Cargar los 3 registros de muestra** si la colección de adjudicatarios
está vacía.
