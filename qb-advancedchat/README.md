# 💬 QB-AdvancedChat - Sistema de Chat Avanzado para QBCore

Un sistema de chat moderno, elegante y completamente funcional para servidores FiveM con QBCore Framework.

## ✨ Características

### 🎨 Interfaz Moderna
- Diseño moderno con efectos glassmorphism
- Animaciones suaves y transiciones fluidas
- Colores personalizados para cada tipo de mensaje
- Indicador de estado en línea
- Contador de caracteres en tiempo real
- Sistema de sugerencias de comandos inteligente

### 📢 Comandos Incluidos

#### Comandos de Proximidad
- `/me [acción]` - Acción en primera persona (15m)
- `/do [descripción]` - Descripción de acción (15m)
- `/ooc [mensaje]` - Chat fuera de rol local (15m)
- `/w [mensaje]` - Susurrar (3m)
- `/s [mensaje]` - Gritar (30m)

#### Comandos Globales
- `/tw [mensaje]` - Enviar un tweet (Twitter global)
- `/anuncio [mensaje]` - Anuncio gubernamental (requiere permisos de admin)
- `/ad [mensaje]` - Anuncio publicitario (cuesta $500)
- `/darkweb [mensaje]` - Chat anónimo de la dark web

#### Comandos de Emergencia
- `/911 [mensaje]` - Llamada de emergencia (solo visible para Policía/EMS)
- `/311 [mensaje]` - Llamada no-emergencia (visible para servicios)

#### Comandos de Trabajo
- `/dep [mensaje]` - Chat del departamento (solo compañeros de trabajo)

#### Comandos Administrativos
- `/clear` - Limpiar tu propio chat
- `/clearall` - Limpiar el chat de todos (requiere permisos de admin)
- `/comandos` - Ver lista de comandos disponibles

### 🎯 Sistema de Permisos
- Permisos basados en roles de QBCore
- Comandos restringidos por trabajo
- Sistema de costos para anuncios publicitarios
- Verificación de permisos en tiempo real

### 🎨 Características Adicionales
- Emojis automáticos (`:D`, `:)`, `:(`, `<3`, etc.)
- Timestamps configurables
- Sistema de proximidad realista
- Límite de mensajes configurable
- Detección automática de URLs
- Menciones con @usuario
- Diferentes colores para cada tipo de mensaje
- Efectos especiales para mensajes importantes

## 📦 Instalación

### 1. Requisitos
- QBCore Framework
- oxmysql

### 2. Instalación del Recurso

1. Descarga o clona este repositorio
2. Copia la carpeta `qb-advancedchat` a tu carpeta de recursos de FiveM
3. Añade esto a tu `server.cfg`:

```cfg
ensure qb-advancedchat
```

4. Reinicia tu servidor

### 3. Desactivar Chat Predeterminado

Asegúrate de desactivar o eliminar cualquier otro recurso de chat que tengas activo para evitar conflictos.

## ⚙️ Configuración

Abre el archivo `config.lua` para personalizar el comportamiento del chat:

```lua
Config.EnableEmojis = true              -- Habilitar emojis automáticos
Config.EnableTimestamps = true          -- Mostrar marcas de tiempo
Config.MaxMessages = 50                 -- Límite de mensajes en pantalla
Config.EnableSuggestions = true         -- Sugerencias de comandos
Config.EnableNotifications = true       -- Notificaciones de nuevos mensajes
```

### Personalizar Distancias

```lua
Config.Distances = {
    whisper = 3.0,      -- Distancia para susurrar
    normal = 15.0,      -- Distancia de chat normal
    shout = 30.0,       -- Distancia para gritar
    me = 15.0,          -- Distancia para /me
    do = 15.0,          -- Distancia para /do
}
```

### Añadir Comandos Personalizados

Puedes añadir tus propios comandos en `config.lua`:

```lua
{
    name = "tucomando",
    help = "Descripción del comando",
    color = "#FF5733",
    icon = "🎉",
    proximity = true,      -- true para proximidad, false para global
    distance = 15.0,       -- distancia si es proximidad
    permission = "admin",  -- opcional: "user", "mod", "admin"
    job = {"police"},      -- opcional: trabajos permitidos
    cost = 100,            -- opcional: costo del comando
    global = false,        -- true para mensaje global
    anonymous = false      -- true para ocultar nombre del autor
}
```

### Añadir Emojis Personalizados

```lua
Config.Emojis = {
    [":D"] = "😀",
    [":)"] = "🙂",
    ["tuemoji"] = "🎮"
}
```

## 🎮 Controles

- **T** - Abrir el chat
- **ENTER** - Enviar mensaje
- **ESC** - Cerrar el chat (o limpiar input si hay texto)
- **/** - Mostrar sugerencias de comandos

## 🎨 Personalización de la UI

### Cambiar Colores

Edita el archivo `html/style.css` para cambiar los colores del tema:

```css
.chat-container {
    background: linear-gradient(135deg, rgba(17, 24, 39, 0.98) 0%, rgba(31, 41, 55, 0.98) 100%);
}
```

### Cambiar Fuente

```css
body {
    font-family: 'TuFuente', sans-serif;
}
```

## 🔧 Solución de Problemas

### El chat no aparece
- Verifica que el recurso esté iniciado correctamente en el servidor
- Revisa la consola F8 en el juego para errores
- Asegúrate de que QBCore esté cargado antes que el chat

### Los comandos no funcionan
- Verifica que tengas los permisos necesarios
- Comprueba que tu trabajo sea el correcto para comandos de trabajo
- Revisa que el formato del comando sea correcto

### Problemas de rendimiento
- Reduce `Config.MaxMessages` en el archivo de configuración
- Desactiva `Config.EnableNotifications` si no las necesitas

## 📝 Registro de Cambios

### Versión 1.0.0
- Lanzamiento inicial
- Sistema de chat con proximidad
- 13+ comandos integrados
- Interfaz moderna con animaciones
- Sistema de permisos
- Sugerencias de comandos
- Soporte para emojis
- Sistema de costos para anuncios

## 🤝 Contribuir

¿Quieres mejorar este recurso? ¡Las contribuciones son bienvenidas!

1. Haz un Fork del proyecto
2. Crea una rama para tu función (`git checkout -b feature/NuevaFuncion`)
3. Commit tus cambios (`git commit -m 'Añadir nueva función'`)
4. Push a la rama (`git push origin feature/NuevaFuncion`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo licencia MIT.

## 🆘 Soporte

Si encuentras algún error o necesitas ayuda:
- Abre un issue en el repositorio
- Contacta al desarrollador

## 🌟 Créditos

Desarrollado con ❤️ para la comunidad de FiveM

---

### 📸 Capturas de Pantalla

El chat incluye:
- ✨ Diseño glassmorphism moderno
- 🎨 Colores personalizados para cada comando
- 📱 Animaciones fluidas
- 🔔 Notificaciones inteligentes
- 💬 Sistema de sugerencias
- ⚡ Rendimiento optimizado

---

**¡Disfruta de tu nuevo sistema de chat avanzado!** 🎉
