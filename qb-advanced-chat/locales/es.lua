local Translations = {
    info = {
        open_hint = 'Pulsa T para chatear',
        muted = 'Estás muteado y no puedes hablar',
    },
    error = {
        no_permission = 'No tienes permisos',
        player_not_found = 'Jugador no encontrado',
        usage = 'Uso: %{usage}',
    },
    commands = {
        ooc = 'Mensaje fuera de rol',
        me = 'Acción personal',
        do = 'Descripción de escena',
        tw = 'Tweet',
        ad = 'Anuncio',
        e911 = 'Emergencias',
        e311 = 'Servicios no urgentes',
        staff = 'Canal Staff',
        job = 'Canal de trabajo',
        pm = 'Mensaje privado',
        r = 'Respuesta rápida (último PM)',
        clear = 'Limpiar chat',
        mute = 'Mutear jugador',
    },
}

Lang = Lang or Locale:new({
    phrases = Translations,
    warnOnMissing = true
})
