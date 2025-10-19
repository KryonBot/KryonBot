# 🚀 Guía de Instalación Rápida - QB-AdvancedChat

## Paso 1: Preparación

### Requisitos previos:
- ✅ Servidor FiveM funcionando
- ✅ QBCore Framework instalado
- ✅ oxmysql instalado y configurado

## Paso 2: Instalación

### 1. Copiar el recurso

Copia la carpeta `qb-advancedchat` completa a tu carpeta de recursos de FiveM:

```
tu-servidor/
├── resources/
│   ├── [qb]/
│   │   ├── qb-core/
│   │   ├── qb-advancedchat/  ← Aquí
│   │   └── ...
```

### 2. Configurar server.cfg

Añade esta línea a tu `server.cfg`:

```cfg
ensure qb-advancedchat
```

**Importante:** Colócala después de `qb-core` pero antes de otros recursos que usen el chat.

```cfg
# Orden recomendado
ensure qb-core
ensure oxmysql
ensure qb-advancedchat
ensure qb-policejob
# ... otros recursos
```

### 3. Desactivar chat anterior (IMPORTANTE)

Si tienes otro recurso de chat, debes desactivarlo:

```cfg
# ensure qb-chat  ← Comenta o elimina esta línea
ensure qb-advancedchat  ← Nueva línea
```

### 4. Reiniciar el servidor

```bash
restart qb-advancedchat
# o
restart all
```

## Paso 3: Verificación

### 1. Verificar que el recurso está activo

En la consola del servidor deberías ver:

```
[QB-AdvancedChat] Sistema de chat cargado correctamente
```

### 2. Probar en el juego

1. Entra al servidor
2. Presiona **T** para abrir el chat
3. Escribe un mensaje y presiona **ENTER**
4. Deberías ver el mensaje en el chat moderno

### 3. Probar comandos

Prueba estos comandos básicos:

```
/me saluda a todos
/do Hay una mochila en el suelo
/ooc Hola, esto es out of character
/w hola (susurro)
/s ¡AYUDA! (grito)
```

## Paso 4: Configuración (Opcional)

### Personalizar el chat

Edita `config.lua` según tus preferencias:

```lua
-- Ejemplo: Cambiar distancia de chat normal
Config.Distances = {
    normal = 20.0,  -- Cambiar de 15 a 20 metros
}

-- Ejemplo: Cambiar costo de anuncios
Config.Commands = {
    -- Buscar el comando "ad" y cambiar:
    cost = 1000,  -- Cambiar de 500 a 1000
}
```

### Ajustar permisos

Los permisos se manejan automáticamente con QBCore, pero puedes modificar en `config.lua`:

```lua
Config.Permissions = {
    user = {
        clearOwnChat = true
    },
    admin = {
        clearAllChat = true,
        useAnnouncements = true
    }
}
```

## 🎨 Personalización Avanzada

### Cambiar colores del tema

Edita `html/style.css`:

```css
/* Línea ~18: Cambiar color de fondo */
.chat-container {
    background: linear-gradient(135deg, 
        rgba(TU_COLOR_1) 0%, 
        rgba(TU_COLOR_2) 100%);
}

/* Línea ~56: Cambiar color del header */
.header-title {
    background: linear-gradient(135deg, 
        #TU_COLOR_1 0%, 
        #TU_COLOR_2 100%);
}
```

### Añadir nuevos comandos

En `config.lua`, añade a `Config.Commands`:

```lua
{
    name = "micomando",
    help = "Descripción de mi comando",
    color = "#FF5733",
    icon = "🎮",
    proximity = true,
    distance = 15.0
}
```

## 🔧 Solución de Problemas Comunes

### Problema: El chat no aparece

**Solución:**
1. Verifica que el recurso esté en `server.cfg`
2. Reinicia el recurso: `restart qb-advancedchat`
3. Revisa la consola del servidor por errores
4. Asegúrate de que no haya conflictos con otros recursos de chat

### Problema: Los comandos no funcionan

**Solución:**
1. Verifica que QBCore esté cargado correctamente
2. Comprueba que tienes los permisos necesarios
3. Para comandos de trabajo, verifica que estés en el trabajo correcto
4. Revisa la sintaxis: `/comando mensaje`

### Problema: El chat aparece pero sin estilos

**Solución:**
1. Verifica que todos los archivos HTML/CSS/JS estén en `html/`
2. Revisa que `fxmanifest.lua` incluya todos los archivos
3. Reinicia el recurso

### Problema: Errores en la consola

**Errores comunes:**

```
SCRIPT ERROR: @qb-advancedchat/server/main.lua
```
**Solución:** Verifica que oxmysql esté cargado antes que el chat

```
exports is not defined
```
**Solución:** Asegúrate de que qb-core esté cargado antes que el chat

## 📊 Verificación Final

Lista de comprobación:

- [ ] El recurso aparece en la lista de recursos del servidor
- [ ] No hay errores en la consola del servidor
- [ ] El chat aparece al presionar T
- [ ] Los mensajes se envían correctamente
- [ ] Los comandos funcionan
- [ ] Los colores y estilos se muestran correctamente
- [ ] El sistema de proximidad funciona

## 🎉 ¡Listo!

Tu sistema de chat avanzado está instalado y funcionando. 

### Comandos útiles para administradores:

```
/clearall - Limpiar el chat de todos
/anuncio [mensaje] - Enviar anuncio gubernamental
```

### Para los jugadores:

```
/comandos - Ver todos los comandos disponibles
/clear - Limpiar tu chat
```

---

## 📞 Soporte

Si tienes problemas:
1. Revisa esta guía nuevamente
2. Verifica la consola por errores específicos
3. Consulta el README.md para más detalles
4. Abre un issue en el repositorio

---

**¡Disfruta tu nuevo sistema de chat!** 💬✨
