# QBCore Advanced Chat

Un sistema de chat avanzado y moderno para servidores FiveM que utilizan QBCore Framework.

## 🌟 Características

### ✨ Interfaz Moderna
- Diseño moderno y elegante con efectos de glassmorphism
- Animaciones suaves y transiciones fluidas
- Interfaz responsive que se adapta a diferentes resoluciones
- Tema oscuro con opacidad ajustable
- Panel de configuración integrado

### 💬 Sistema de Chat Avanzado
- **Chat Local**: Mensajes visibles solo para jugadores cercanos (20m)
- **Comandos de Roleplay**: `/me`, `/do`, `/try` con efectos especiales
- **Chat OOC**: Comunicación fuera de personaje
- **Susurros y Gritos**: `/whisper` (3m) y `/shout` (50m)
- **Chat de Administración**: Comandos exclusivos para staff

### 🛡️ Sistema Anti-Spam
- Detección automática de spam
- Castigos configurables (mute, kick, ban)
- Sistema de cooldown entre mensajes

### 🎨 Personalización
- Colores personalizables por comando
- Tamaño de fuente ajustable
- Opacidad del chat configurable
- Timestamps opcionales
- Sonidos del chat activables/desactivables

### 🔧 Funciones Administrativas
- Comando `/mute` y `/unmute` para silenciar jugadores
- Sistema de permisos basado en QBCore
- Logs detallados de todos los mensajes
- Comando `/announce` para anuncios globales

## 📦 Instalación

1. **Descargar el recurso**
   ```bash
   git clone https://github.com/tu-usuario/qb-advancedchat.git
   ```

2. **Colocar en la carpeta de recursos**
   - Coloca la carpeta `qb-advancedchat` en tu directorio `resources`

3. **Agregar al server.cfg**
   ```cfg
   ensure qb-advancedchat
   ```

4. **Configurar dependencias**
   - Asegúrate de tener `qb-core` iniciado antes que este recurso
   - Si usas `oxmysql`, asegúrate de que esté disponible

## 🎮 Comandos Disponibles

### 👥 Comandos de Usuario
| Comando | Descripción | Rango |
|---------|-------------|--------|
| `/me [acción]` | Acción en tercera persona (20m) | Usuario |
| `/do [descripción]` | Descripción del entorno (20m) | Usuario |
| `/try [acción]` | Intento con éxito/fallo aleatorio (20m) | Usuario |
| `/ooc [mensaje]` | Mensaje fuera de personaje (Global) | Usuario |
| `/whisper [mensaje]` | Susurrar (3m) | Usuario |
| `/shout [mensaje]` | Gritar (50m) | Usuario |
| `/clearchat` | Limpiar tu chat | Usuario |
| `/togglechat` | Mostrar/ocultar chat | Usuario |
| `/chathelp` | Mostrar ayuda del chat | Usuario |

### 🛡️ Comandos de Administración
| Comando | Descripción | Rango |
|---------|-------------|--------|
| `/a [mensaje]` | Chat de administradores | Admin |
| `/announce [mensaje]` | Anuncio global | Admin |
| `/mute [id] [tiempo]` | Silenciar jugador | Admin |
| `/unmute [id]` | Quitar silencio | Admin |

## ⚙️ Configuración

### config.lua
```lua
Config = {}

-- Configuración general
Config.MaxMessages = 100 -- Máximo de mensajes en pantalla
Config.MessageTimeout = 10000 -- Tiempo de vida del mensaje (ms)
Config.EnableSounds = true -- Sonidos del chat
Config.EnableTimestamps = true -- Mostrar timestamps
Config.Enable24HourFormat = false -- Formato de hora

-- Anti-spam
Config.AntiSpam = {
    enabled = true,
    maxMessages = 5, -- Máximo mensajes por intervalo
    interval = 10000, -- Intervalo en ms
    punishment = 'mute' -- 'mute', 'kick', 'ban'
}
```

### Personalizar Comandos
```lua
Config.Commands = {
    ['comando'] = {
        description = 'Descripción del comando',
        color = '#COLOR_HEX',
        prefix = '[PREFIJO]',
        range = 20.0, -- 0 = global
        permission = 'user' -- 'user', 'mod', 'admin', 'god'
    }
}
```

## 🎨 Personalización de Interfaz

### Cambiar Colores
Edita las variables CSS en `html/style.css`:
```css
:root {
    --primary-color: #667eea;
    --secondary-color: #764ba2;
    --accent-color: #f093fb;
    /* ... más colores */
}
```

### Modificar Animaciones
Las animaciones se pueden desactivar desde el panel de configuración o modificar en el CSS.

## 🔧 Controles

- **T**: Abrir chat
- **Enter**: Enviar mensaje
- **Escape**: Cerrar chat
- **Tab**: Autocompletar comando
- **↑/↓**: Navegar sugerencias
- **Rueda del ratón**: Scroll del chat

## 🐛 Solución de Problemas

### El chat no aparece
1. Verifica que `qb-core` esté iniciado
2. Revisa la consola por errores
3. Asegúrate de que el jugador esté spawneado

### Los comandos no funcionan
1. Verifica los permisos en QBCore
2. Revisa que el jugador tenga los permisos necesarios
3. Comprueba la configuración de comandos

### Problemas de rendimiento
1. Reduce `Config.MaxMessages`
2. Aumenta `Config.MessageTimeout`
3. Desactiva las animaciones

## 📝 Changelog

### v1.0.0
- Lanzamiento inicial
- Sistema de chat completo
- Interfaz moderna
- Comandos de roleplay
- Sistema anti-spam
- Panel de configuración

## 🤝 Contribuir

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver `LICENSE` para más detalles.

## 🙏 Créditos

- **QBCore Framework** - Framework base
- **FiveM Community** - Inspiración y soporte
- **Inter Font** - Tipografía utilizada
- **Font Awesome** - Iconos

## 📞 Soporte

Si necesitas ayuda o tienes alguna pregunta:

1. Abre un issue en GitHub
2. Únete a nuestro Discord: [Enlace del Discord]
3. Revisa la documentación completa

---

**¡Disfruta de tu nuevo sistema de chat avanzado! 🎉**