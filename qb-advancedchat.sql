-- QBCore Advanced Chat Database Tables
-- Opcional: Para funciones avanzadas como historial de chat, reportes, etc.

-- Tabla para logs de chat (opcional)
CREATE TABLE IF NOT EXISTS `chat_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `player_id` varchar(50) NOT NULL,
  `player_name` varchar(100) NOT NULL,
  `message` text NOT NULL,
  `command` varchar(50) DEFAULT 'say',
  `timestamp` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `server_id` int(11) DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`),
  KEY `timestamp` (`timestamp`),
  KEY `command` (`command`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla para jugadores silenciados (opcional - alternativa a memoria)
CREATE TABLE IF NOT EXISTS `chat_mutes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `player_id` varchar(50) NOT NULL,
  `muted_by` varchar(50) NOT NULL,
  `reason` text DEFAULT NULL,
  `muted_until` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `active` tinyint(1) DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `player_id` (`player_id`),
  KEY `muted_by` (`muted_by`),
  KEY `active` (`active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla para configuraciones personalizadas de jugadores (opcional)
CREATE TABLE IF NOT EXISTS `chat_settings` (
  `player_id` varchar(50) NOT NULL,
  `setting_name` varchar(50) NOT NULL,
  `setting_value` text NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`player_id`, `setting_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla para reportes de chat (opcional)
CREATE TABLE IF NOT EXISTS `chat_reports` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `reporter_id` varchar(50) NOT NULL,
  `reported_id` varchar(50) NOT NULL,
  `message_id` int(11) DEFAULT NULL,
  `reason` text NOT NULL,
  `status` enum('pending','reviewed','resolved','dismissed') DEFAULT 'pending',
  `reviewed_by` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `reporter_id` (`reporter_id`),
  KEY `reported_id` (`reported_id`),
  KEY `status` (`status`),
  KEY `message_id` (`message_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insertar configuraciones por defecto
INSERT IGNORE INTO `chat_settings` (`player_id`, `setting_name`, `setting_value`) VALUES
('default', 'enable_sounds', 'true'),
('default', 'enable_timestamps', 'true'),
('default', 'enable_animations', 'true'),
('default', 'chat_opacity', '0.9'),
('default', 'font_size', '14');