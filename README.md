# Chat Avanzado para QBCore

Un sistema de chat moderno, avanzado y completamente funcional para servidores FiveM con QBCore.

## 🚀 Características

### ✨ Interfaz Moderna
- **Diseño responsivo** con tema oscuro/claro
- **Animaciones suaves** y efectos visuales
- **Interfaz intuitiva** fácil de usar
- **Tema personalizable** (oscuro, claro, automático)

### 💬 Canales de Chat
- **Local** - Chat de proximidad (15m de rango)
- **Global** - Chat de todo el servidor
- **OOC** - Out of Character
- **Acción** - Comando /me para acciones
- **Descripción** - Comando /do para descripciones
- **Admin** - Solo administradores
- **Policía** - Solo miembros de la policía
- **EMS** - Solo personal médico
- **Mecánico** - Solo mecánicos

### 🎯 Funcionalidades Avanzadas
- **Sistema de emojis** con conversión automática
- **Menciones** con notificaciones (@usuario)
- **Autocompletado** de comandos y jugadores
- **Historial de mensajes** con navegación
- **Efectos de sonido** configurables
- **Animaciones** de escritura
- **Sistema de permisos** por trabajo/rango

### 🛠️ Comandos de Administración
- `/mute [id] [tiempo]` - Silenciar jugador
- `/unmute [id]` - Desilenciar jugador
- `/clearchat` - Limpiar chat global
- `/announce [mensaje]` - Anuncio global
- `/pm [id] [mensaje]` - Mensaje privado
- `/report [id] [razón]` - Reportar jugador

### 🎨 Personalización
- **Configuración en tiempo real**
- **Múltiples temas** visuales
- **Sonidos personalizables**
- **Animaciones opcionales**
- **Notificaciones configurables**

## 📦 Instalación

1. **Descargar el script** y colocarlo en la carpeta `resources`
2. **Asegurarse** de tener QBCore y oxmysql instalados
3. **Agregar** `ensure qb-chat` al `server.cfg`
4. **Reiniciar** el servidor

## ⚙️ Configuración

### Archivo `config.lua`
```lua
-- Configuración general
Config.Debug = false
Config.MaxMessageLength = 200
Config.MaxHistoryMessages = 100
Config.ChatFadeTime = 300000 -- 5 minutos
Config.EnableSounds = true
Config.EnableAnimations = true
```

### Canales personalizables
Puedes modificar los canales en `config.lua`:
```lua
Config.Channels = {
    ['local'] = {
        name = 'Local',
        color = '#ffffff',
        range = 15.0,
        command = 'local',
        description = 'Chat local (15m de rango)'
    },
    -- Más canales...
}
```

## 🎮 Uso

### Comandos Básicos
- **T** - Abrir/cerrar chat
- **Y** - Chat local
- **U** - Chat OOC
- **Enter** - Enviar mensaje
- **Escape** - Cerrar sugerencias
- **Tab** - Navegar sugerencias

### Comandos de Chat
- `/local [mensaje]` - Chat local
- `/global [mensaje]` - Chat global
- `/ooc [mensaje]` - Out of Character
- `/me [acción]` - Acción de personaje
- `/do [descripción]` - Descripción de entorno
- `/clear` - Limpiar historial
- `/chat` - Abrir/cerrar chat

### Emojis Soportados
- `:)` 😊
- `:(` 😢
- `:D` 😃
- `:P` 😛
- `:o` 😮
- `:|` 😐
- `:/` 😕
- `:*` 😘
- `<3` ❤️
- `:thumbsup:` 👍
- `:thumbsdown:` 👎
- `:fire:` 🔥
- `:100:` 💯
- `:ok:` 👌
- `:clap:` 👏

## 🔧 Personalización Avanzada

### Agregar Nuevos Canales
```lua
-- En config.lua
Config.Channels['nuevo_canal'] = {
    name = 'Nuevo Canal',
    color = '#ff6b6b',
    range = 0.0, -- 0 = global
    command = 'nuevo',
    description = 'Descripción del canal',
    permission = 'admin' -- Opcional
}
```

### Agregar Nuevos Emojis
```lua
-- En config.lua
Config.Emojis[':nuevo:'] = '🆕'
```

### Personalizar Colores
```lua
-- En config.lua
Config.RankColors = {
    ['user'] = '#ffffff',
    ['mod'] = '#00ff00',
    ['admin'] = '#ff0000',
    ['owner'] = '#ff00ff'
}
```

## 🐛 Solución de Problemas

### El chat no se abre
- Verificar que QBCore esté funcionando
- Comprobar la consola del servidor por errores
- Asegurarse de que el recurso esté iniciado

### Los sonidos no funcionan
- Verificar que `Config.EnableSounds = true`
- Comprobar que los archivos de sonido estén en `html/sounds/`

### Los permisos no funcionan
- Verificar la configuración de trabajos en QBCore
- Comprobar que los permisos estén configurados correctamente

## 📝 Changelog

### v1.0.0
- ✨ Lanzamiento inicial
- 💬 Sistema de chat completo
- 🎨 Interfaz moderna
- 🛠️ Comandos de administración
- 🎯 Funcionalidades avanzadas

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Por favor:
1. Fork el proyecto
2. Crea una rama para tu feature
3. Commit tus cambios
4. Push a la rama
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👥 Soporte

Para soporte y preguntas:
- Abre un issue en GitHub
- Contacta al desarrollador
- Únete al servidor de Discord

---

**¡Disfruta del mejor sistema de chat para QBCore!** 🎉