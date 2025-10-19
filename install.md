# Guía de Instalación - Chat Avanzado QBCore

## 📋 Requisitos Previos

Antes de instalar el script, asegúrate de tener:

- ✅ **FiveM Server** funcionando
- ✅ **QBCore Framework** instalado y configurado
- ✅ **oxmysql** instalado y configurado
- ✅ **Permisos de administrador** en el servidor

## 🚀 Instalación Paso a Paso

### 1. Descargar el Script
```bash
# Clona o descarga el repositorio
git clone [URL_DEL_REPOSITORIO]
# O descarga el ZIP y extráelo
```

### 2. Colocar en el Servidor
```bash
# Copia la carpeta del script a tu directorio resources
cp -r qb-chat /path/to/your/server/resources/
```

### 3. Configurar server.cfg
Abre tu archivo `server.cfg` y agrega:
```cfg
# Chat Avanzado QBCore
ensure qb-chat
```

### 4. Verificar Dependencias
Asegúrate de que estas dependencias estén en tu `server.cfg`:
```cfg
# Dependencias requeridas
ensure oxmysql
ensure qb-core
```

### 5. Configurar Base de Datos
No se requiere configuración adicional de base de datos para este script.

### 6. Reiniciar el Servidor
```bash
# Reinicia tu servidor FiveM
restart qb-chat
# O reinicia todo el servidor
```

## ⚙️ Configuración Inicial

### 1. Verificar Instalación
- Conecta al servidor
- Presiona **T** para abrir el chat
- Verifica que aparezcan los canales disponibles

### 2. Configurar Permisos (Opcional)
Si quieres personalizar los permisos, edita `config.lua`:

```lua
-- Ejemplo: Cambiar rango para chat de policía
Config.Channels['police'] = {
    name = 'Policía',
    color = '#0066cc',
    range = 0.0,
    command = 'police',
    description = 'Chat de policía',
    permission = 'police' -- Cambiar por el nombre de tu trabajo
}
```

### 3. Personalizar Tema
Los jugadores pueden cambiar el tema usando:
- `/chattema dark` - Tema oscuro
- `/chattema light` - Tema claro
- `/chattema auto` - Automático

## 🔧 Configuración Avanzada

### Personalizar Canales
Edita `config.lua` para agregar o modificar canales:

```lua
-- Agregar nuevo canal
Config.Channels['gang'] = {
    name = 'Gang',
    color = '#ff6b6b',
    range = 0.0,
    command = 'gang',
    description = 'Chat de gang',
    permission = 'gang_member'
}
```

### Personalizar Emojis
```lua
-- Agregar nuevos emojis
Config.Emojis[':rocket:'] = '🚀'
Config.Emojis[':money:'] = '💰'
Config.Emojis[':car:'] = '🚗'
```

### Personalizar Colores
```lua
-- Cambiar colores de rangos
Config.RankColors = {
    ['user'] = '#ffffff',
    ['mod'] = '#00ff00',
    ['admin'] = '#ff0000',
    ['owner'] = '#ff00ff',
    ['vip'] = '#ffd700' -- Nuevo rango
}
```

## 🎮 Comandos de Prueba

Después de la instalación, prueba estos comandos:

### Comandos Básicos
```
/chathelp          # Mostrar ayuda
/chatinfo          # Información del chat
/players           # Lista de jugadores
/serverinfo        # Información del servidor
```

### Comandos de Chat
```
/local Hola mundo  # Chat local
/global Hola todos # Chat global
/ooc Esto es OOC   # Out of Character
/me saluda         # Acción de personaje
/do El sol brilla  # Descripción de entorno
```

### Comandos de Administración (Solo Admin)
```
/mute 1 10         # Silenciar jugador ID 1 por 10 minutos
/unmute 1          # Desilenciar jugador ID 1
/clearchat         # Limpiar chat global
/announce Mensaje  # Anuncio global
```

## 🐛 Solución de Problemas

### El chat no aparece
1. Verifica que el recurso esté iniciado: `status qb-chat`
2. Revisa la consola del servidor por errores
3. Asegúrate de que QBCore esté funcionando

### Los comandos no funcionan
1. Verifica que tengas los permisos necesarios
2. Revisa la configuración de trabajos en QBCore
3. Comprueba que el script esté correctamente instalado

### Errores de base de datos
1. Asegúrate de que oxmysql esté funcionando
2. Verifica la conexión a la base de datos
3. Revisa los logs del servidor

### Problemas de rendimiento
1. Ajusta `Config.MaxHistoryMessages` en `config.lua`
2. Reduce `Config.ChatFadeTime` si es necesario
3. Desactiva animaciones si hay lag: `Config.EnableAnimations = false`

## 📞 Soporte

Si encuentras problemas:

1. **Revisa los logs** del servidor
2. **Verifica la configuración** en `config.lua`
3. **Comprueba las dependencias** (QBCore, oxmysql)
4. **Abre un issue** en GitHub con detalles del error

## 🔄 Actualizaciones

Para actualizar el script:

1. **Haz backup** de tu configuración personalizada
2. **Descarga la nueva versión**
3. **Reemplaza los archivos** (excepto `config.lua` si lo modificaste)
4. **Reinicia el servidor**

## ✅ Verificación Final

Después de la instalación, verifica que:

- [ ] El chat se abre con la tecla **T**
- [ ] Los canales aparecen correctamente
- [ ] Los comandos básicos funcionan
- [ ] Los permisos se aplican correctamente
- [ ] No hay errores en la consola
- [ ] Los sonidos funcionan (si están habilitados)

---

**¡Instalación completada! Disfruta de tu nuevo sistema de chat.** 🎉