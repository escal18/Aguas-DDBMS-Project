CREATE TABLE USERS (
    user_id VARCHAR(50) PRIMARY KEY, 
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL, 
    password_hash VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE
);

-- Fragmento m1: Administradores activos (Nodo de Control Maestro)
CREATE VIEW USERS_M1 AS 
SELECT * FROM USERS 
WHERE role = 'Admin' AND is_active = TRUE;

-- Fragmento m2: Ciudadanos activos (Nodo de Usuarios)
CREATE VIEW USERS_M2 AS 
SELECT * FROM USERS 
WHERE role = 'Citizen' AND is_active = TRUE;

-- Fragmento m3: Cuentas inactivas o suspendidas
CREATE VIEW USERS_M3 AS 
SELECT * FROM USERS 
WHERE is_active = FALSE;


CREATE TABLE REPORTS (
    report_id VARCHAR(50) PRIMARY KEY,
    user_id VARCHAR(50),
    incident_type VARCHAR(50), 
    description TEXT, 
    status VARCHAR(20), 
    created_at DATETIME,
    image_url VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES USERS(user_id) ON DELETE CASCADE
);

-- Fragmento m1: Accidentes viales pendientes (Nodo de Emergencia Vial)
CREATE VIEW REPORTS_M1 AS 
SELECT * FROM REPORTS 
WHERE incident_type = 'Accident' AND status = 'Pending';

-- Fragmento m2: Inundaciones activas (Nodo de Riesgo Hidrológico)
CREATE VIEW REPORTS_M2 AS 
SELECT * FROM REPORTS 
WHERE incident_type = 'Flood' AND status = 'Pending';

-- Fragmento m3: Casos resueltos u otros incidentes (Nodo de Histórico)
CREATE VIEW REPORTS_M3 AS 
SELECT * FROM REPORTS 
WHERE status = 'Resolved' OR (incident_type NOT IN ('Accident', 'Flood'));


CREATE TABLE WEATHER_DATA (
    weather_id VARCHAR(50) PRIMARY KEY,
    report_id VARCHAR(50),
    temperature DECIMAL(5,2),
    humidity INT,
    weather_condition VARCHAR(50),
    FOREIGN KEY (report_id) REFERENCES REPORTS(report_id) ON DELETE CASCADE
);

-- Fragmento m1: Condiciones de tormenta severa
CREATE VIEW WEATHER_M1 AS 
SELECT * FROM WEATHER_DATA 
WHERE weather_condition = 'Rain' AND humidity > 80;

-- Fragmento m2: Condiciones de frío intenso o heladas
CREATE VIEW WEATHER_M2 AS 
SELECT * FROM WEATHER_DATA 
WHERE temperature < 10.0 AND weather_condition != 'Rain';

-- Fragmento m3: Condiciones climáticas estables
CREATE VIEW WEATHER_M3 AS 
SELECT * FROM WEATHER_DATA 
WHERE weather_condition = 'Clear';


CREATE TABLE GEOLOCATION_DATA (
    geo_id VARCHAR(50) PRIMARY KEY,
    report_id VARCHAR(50),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    address_text VARCHAR(255), 
    FOREIGN KEY (report_id) REFERENCES REPORTS(report_id) ON DELETE CASCADE
);

-- Fragmento m1: Periferia Norte de la ciudad
CREATE VIEW GEO_M1 AS 
SELECT * FROM GEOLOCATION_DATA 
WHERE latitude > 21.90 AND address_text NOT LIKE '%Centro%';

-- Fragmento m2: Periferia Sur de la ciudad
CREATE VIEW GEO_M2 AS 
SELECT * FROM GEOLOCATION_DATA 
WHERE latitude <= 21.90 AND address_text NOT LIKE '%Centro%';

-- Fragmento m3: Zona Centro (Núcleo urbano central)
CREATE VIEW GEO_M3 AS 
SELECT * FROM GEOLOCATION_DATA 
WHERE address_text LIKE '%Centro%';


CREATE TABLE COMMENTS (
    comment_id VARCHAR(50) PRIMARY KEY,
    report_id VARCHAR(50),
    user_id VARCHAR(50),
    comment_text TEXT,
    FOREIGN KEY (report_id) REFERENCES REPORTS(report_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES USERS(user_id) ON DELETE CASCADE
);

-- Fragmento m1: Comentarios críticos de usuarios externos
CREATE VIEW COMMENTS_M1 AS 
SELECT * FROM COMMENTS 
WHERE user_id LIKE 'GOOG%' AND comment_text LIKE '%urgent%';

-- Fragmento m2: Interacciones generales y seguimiento
CREATE VIEW COMMENTS_M2 AS 
SELECT * FROM COMMENTS 
WHERE comment_text NOT LIKE '%urgent%';

-- Fragmento m3 (Derivada): Comentarios asociados a accidentes activos
CREATE VIEW COMMENTS_M3 AS 
SELECT * FROM COMMENTS 
WHERE report_id IN (SELECT report_id FROM REPORTS WHERE incident_type = 'Accident');


CREATE TABLE SYSTEM_LOGS (
    log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    event_type VARCHAR(30),
    client_ip VARCHAR(45),
    event_status VARCHAR(10), 
    executed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Fragmento m1: Errores de replicación entre nodos
CREATE VIEW LOGS_M1 AS 
SELECT * FROM SYSTEM_LOGS 
WHERE event_type = 'Replication' AND event_status = 'Failure';

-- Fragmento m2: Auditoría de accesos exitosos
CREATE VIEW LOGS_M2 AS 
SELECT * FROM SYSTEM_LOGS 
WHERE event_type = 'Access' AND event_status = 'Success';

-- Fragmento m3: Otros eventos del sistema operativo
CREATE VIEW LOGS_M3 AS 
SELECT * FROM SYSTEM_LOGS 
WHERE event_type NOT IN ('Replication', 'Access');