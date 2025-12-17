

USE parking_lot_system;



SELECT 
    u.id_usuario,
    u.codigo_usuario,
    td.nombre_tipo AS tipo_documento,
    td.abreviatura AS abrev_documento,
    u.numero_documento,
    u.nombre_completo,
    u.email,
    u.celular,
    u.fotografia,
    p.nombre_perfil AS perfil,
    p.descripcion AS descripcion_perfil,
    e.nombre_estado AS estado,
    u.fecha_registro,
    u.fecha_actualizacion
FROM usuarios u
INNER JOIN tipo_documento td ON u.id_tipo_documento = td.id_tipo_documento
INNER JOIN perfil_usuario p ON u.id_perfil = p.id_perfil
INNER JOIN estado_usuario e ON u.id_estado = e.id_estado
ORDER BY u.codigo_usuario;



SELECT 
    v.id_vehiculo,
    v.placa,
    c.nombre_color AS color,
    m.nombre_marca AS marca,
    v.modelo,
    tv.nombre_tipo AS tipo_vehiculo,
    v.fecha_registro,
    u.codigo_usuario AS codigo_propietario,
    u.nombre_completo AS nombre_propietario,
    u.numero_documento AS documento_propietario,
    u.email AS email_propietario,
    u.celular AS celular_propietario,
    p.nombre_perfil AS perfil_propietario
FROM vehiculos v
INNER JOIN color_vehiculo c ON v.id_color = c.id_color
INNER JOIN marca_vehiculo m ON v.id_marca = m.id_marca
INNER JOIN tipo_vehiculo tv ON v.id_tipo_vehiculo = tv.id_tipo_vehiculo
INNER JOIN usuarios u ON v.id_usuario_propietario = u.id_usuario
INNER JOIN perfil_usuario p ON u.id_perfil = p.id_perfil
ORDER BY v.placa;


SELECT 
    m.id_movimiento,
    m.fecha_hora,
    DATE(m.fecha_hora) AS fecha,
    TIME(m.fecha_hora) AS hora,
    v.placa AS placa_vehiculo,
    v.modelo,
    tv.nombre_tipo AS tipo_vehiculo,
    ma.nombre_marca AS marca,
    co.nombre_color AS color,
    p.nombre_puerta AS puerta_acceso,
    p.ubicacion AS ubicacion_puerta,
    cel.codigo_celda AS celda_asignada,
    a.nombre_area AS area,
    a.piso_nivel,
    u.nombre_completo AS registrado_por,
    m.observaciones
FROM movimientos_parqueo m
INNER JOIN tipo_movimiento tm ON m.id_tipo_movimiento = tm.id_tipo_movimiento
INNER JOIN vehiculos v ON m.id_vehiculo = v.id_vehiculo
INNER JOIN tipo_vehiculo tv ON v.id_tipo_vehiculo = tv.id_tipo_vehiculo
INNER JOIN marca_vehiculo ma ON v.id_marca = ma.id_marca
INNER JOIN color_vehiculo co ON v.id_color = co.id_color
INNER JOIN puerta_acceso p ON m.id_puerta = p.id_puerta
LEFT JOIN celdas_parqueo cel ON m.id_celda = cel.id_celda
LEFT JOIN area_parqueo a ON cel.id_area = a.id_area
INNER JOIN usuarios u ON m.id_usuario_registro = u.id_usuario
WHERE tm.nombre_tipo = 'Entrada'
ORDER BY m.fecha_hora DESC;



SELECT 
    m.id_movimiento,
    m.fecha_hora,
    DATE(m.fecha_hora) AS fecha,
    TIME(m.fecha_hora) AS hora,
    v.placa AS placa_vehiculo,
    v.modelo,
    tv.nombre_tipo AS tipo_vehiculo,
    ma.nombre_marca AS marca,
    co.nombre_color AS color,
    p.nombre_puerta AS puerta_salida,
    p.ubicacion AS ubicacion_puerta,
    cel.codigo_celda AS celda_utilizada,
    u.nombre_completo AS registrado_por,
    m.observaciones
FROM movimientos_parqueo m
INNER JOIN tipo_movimiento tm ON m.id_tipo_movimiento = tm.id_tipo_movimiento
INNER JOIN vehiculos v ON m.id_vehiculo = v.id_vehiculo
INNER JOIN tipo_vehiculo tv ON v.id_tipo_vehiculo = tv.id_tipo_vehiculo
INNER JOIN marca_vehiculo ma ON v.id_marca = ma.id_marca
INNER JOIN color_vehiculo co ON v.id_color = co.id_color
INNER JOIN puerta_acceso p ON m.id_puerta = p.id_puerta
LEFT JOIN celdas_parqueo cel ON m.id_celda = cel.id_celda
INNER JOIN usuarios u ON m.id_usuario_registro = u.id_usuario
WHERE tm.nombre_tipo = 'Salida'
ORDER BY m.fecha_hora DESC;



SELECT 
    i.id_incidencia,
    i.codigo_incidencia,
    i.fecha_hora,
    DATE(i.fecha_hora) AS fecha,
    TIME(i.fecha_hora) AS hora,
    ti.nombre_tipo AS tipo_incidencia,
    v.placa AS placa_vehiculo,
    v.modelo AS modelo_vehiculo,
    ma.nombre_marca AS marca_vehiculo,
    co.nombre_color AS color_vehiculo,
    tv.nombre_tipo AS tipo_vehiculo,
    prop.nombre_completo AS propietario,
    prop.celular AS celular_propietario,
    i.descripcion,
    u.nombre_completo AS registrado_por
FROM incidencias i
INNER JOIN tipo_incidencia ti ON i.id_tipo_incidencia = ti.id_tipo_incidencia
INNER JOIN vehiculos v ON i.id_vehiculo = v.id_vehiculo
INNER JOIN marca_vehiculo ma ON v.id_marca = ma.id_marca
INNER JOIN color_vehiculo co ON v.id_color = co.id_color
INNER JOIN tipo_vehiculo tv ON v.id_tipo_vehiculo = tv.id_tipo_vehiculo
INNER JOIN usuarios prop ON v.id_usuario_propietario = prop.id_usuario
INNER JOIN usuarios u ON i.id_usuario_registro = u.id_usuario
ORDER BY i.fecha_hora DESC;



SELECT 
    DATE('2024-12-16') AS fecha_consulta,
    DAYNAME('2024-12-16') AS nombre_dia,
    DAYOFWEEK('2024-12-16') AS numero_dia,
    COUNT(DISTINCT v.id_vehiculo) AS total_vehiculos_restringidos,
    GROUP_CONCAT(DISTINCT r.ultimo_digito_placa ORDER BY r.ultimo_digito_placa SEPARATOR ', ') AS digitos_restringidos
FROM restriccion_pico_placa r
INNER JOIN dia_semana ds ON r.id_dia = ds.id_dia
INNER JOIN vehiculos v ON RIGHT(v.placa, 1) = r.ultimo_digito_placa
WHERE ds.numero_dia = DAYOFWEEK('2024-12-16')
  AND r.activo = TRUE
  AND '2024-12-16' >= r.fecha_inicio
  AND (r.fecha_fin IS NULL OR '2024-12-16' <= r.fecha_fin);

SELECT 
    v.placa,
    v.modelo,
    ma.nombre_marca AS marca,
    tv.nombre_tipo AS tipo_vehiculo,
    RIGHT(v.placa, 1) AS ultimo_digito,
    u.nombre_completo AS propietario,
    u.celular AS contacto,
    ds.nombre_dia AS dia_restriccion
FROM vehiculos v
INNER JOIN marca_vehiculo ma ON v.id_marca = ma.id_marca
INNER JOIN tipo_vehiculo tv ON v.id_tipo_vehiculo = tv.id_tipo_vehiculo
INNER JOIN usuarios u ON v.id_usuario_propietario = u.id_usuario
INNER JOIN restriccion_pico_placa r ON RIGHT(v.placa, 1) = r.ultimo_digito_placa
INNER JOIN dia_semana ds ON r.id_dia = ds.id_dia
WHERE ds.numero_dia = DAYOFWEEK('2024-12-16')
  AND r.activo = TRUE
  AND '2024-12-16' >= r.fecha_inicio
  AND (r.fecha_fin IS NULL OR '2024-12-16' <= r.fecha_fin)
ORDER BY v.placa;


SELECT 
    DATE('2024-12-12') AS fecha_consulta,
    COUNT(DISTINCT oc.id_celda) AS total_celdas_ocupadas,
    SUM(CASE WHEN tv.nombre_tipo = 'Carro' THEN 1 ELSE 0 END) AS celdas_carros_ocupadas,
    SUM(CASE WHEN tv.nombre_tipo = 'Moto' THEN 1 ELSE 0 END) AS celdas_motos_ocupadas
FROM ocupacion_celdas oc
INNER JOIN celdas_parqueo cp ON oc.id_celda = cp.id_celda
INNER JOIN tipo_vehiculo tv ON cp.id_tipo_vehiculo = tv.id_tipo_vehiculo
WHERE DATE(oc.fecha_hora_entrada) <= '2024-12-12'
  AND (oc.fecha_hora_salida IS NULL OR DATE(oc.fecha_hora_salida) >= '2024-12-12');

SELECT 
    a.nombre_area,
    a.piso_nivel,
    tv.nombre_tipo AS tipo_celda,
    COUNT(DISTINCT oc.id_celda) AS celdas_ocupadas,
    COUNT(DISTINCT cp.id_celda) AS total_celdas_area,
    ROUND((COUNT(DISTINCT oc.id_celda) / COUNT(DISTINCT cp.id_celda)) * 100, 2) AS porcentaje_ocupacion
FROM area_parqueo a
INNER JOIN celdas_parqueo cp ON a.id_area = cp.id_area
LEFT JOIN ocupacion_celdas oc ON cp.id_celda = oc.id_celda 
    AND DATE(oc.fecha_hora_entrada) <= '2024-12-12'
    AND (oc.fecha_hora_salida IS NULL OR DATE(oc.fecha_hora_salida) >= '2024-12-12')
INNER JOIN tipo_vehiculo tv ON cp.id_tipo_vehiculo = tv.id_tipo_vehiculo
GROUP BY a.nombre_area, a.piso_nivel, tv.nombre_tipo
ORDER BY a.nombre_area, tv.nombre_tipo;



SELECT 
    cp.codigo_celda,
    a.nombre_area,
    a.piso_nivel,
    tv.nombre_tipo AS tipo_celda,
    COUNT(oc.id_ocupacion) AS veces_usada,
    SUM(oc.tiempo_ocupacion_minutos) AS minutos_totales_ocupada,
    ROUND(AVG(oc.tiempo_ocupacion_minutos), 2) AS promedio_minutos_por_uso,
    MIN(oc.fecha_hora_entrada) AS primera_ocupacion,
    MAX(oc.fecha_hora_entrada) AS ultima_ocupacion
FROM celdas_parqueo cp
INNER JOIN area_parqueo a ON cp.id_area = a.id_area
INNER JOIN tipo_vehiculo tv ON cp.id_tipo_vehiculo = tv.id_tipo_vehiculo
INNER JOIN ocupacion_celdas oc ON cp.id_celda = oc.id_celda
WHERE DATE(oc.fecha_hora_entrada) BETWEEN '2024-12-10' AND '2024-12-13'
GROUP BY cp.id_celda, cp.codigo_celda, a.nombre_area, a.piso_nivel, tv.nombre_tipo
ORDER BY veces_usada DESC, minutos_totales_ocupada DESC
LIMIT 20;

SELECT 
    cp.codigo_celda,
    a.nombre_area,
    a.piso_nivel,
    COUNT(oc.id_ocupacion) AS numero_usos,
    ROUND(SUM(oc.tiempo_ocupacion_minutos) / 60, 2) AS horas_totales_ocupada,
    ROUND(AVG(oc.tiempo_ocupacion_minutos) / 60, 2) AS horas_promedio_por_uso
FROM celdas_parqueo cp
INNER JOIN area_parqueo a ON cp.id_area = a.id_area
INNER JOIN ocupacion_celdas oc ON cp.id_celda = oc.id_celda
WHERE DATE(oc.fecha_hora_entrada) BETWEEN '2024-12-10' AND '2024-12-13'
  AND oc.tiempo_ocupacion_minutos IS NOT NULL
GROUP BY cp.id_celda, cp.codigo_celda, a.nombre_area, a.piso_nivel
ORDER BY horas_totales_ocupada DESC
LIMIT 10;



SELECT 
    v.placa,
    v.modelo,
    ma.nombre_marca AS marca,
    co.nombre_color AS color,
    tv.nombre_tipo AS tipo_vehiculo,
    u.nombre_completo AS propietario,
    u.celular AS contacto,
    COUNT(DISTINCT oc.id_ocupacion) AS total_visitas,
    SUM(oc.tiempo_ocupacion_minutos) AS minutos_totales,
    ROUND(SUM(oc.tiempo_ocupacion_minutos) / 60, 2) AS horas_totales,
    ROUND(AVG(oc.tiempo_ocupacion_minutos), 2) AS promedio_minutos_por_visita,
    MIN(oc.fecha_hora_entrada) AS primera_visita,
    MAX(oc.fecha_hora_entrada) AS ultima_visita,
    DATEDIFF(MAX(oc.fecha_hora_entrada), MIN(oc.fecha_hora_entrada)) AS dias_entre_primera_y_ultima
FROM vehiculos v
INNER JOIN marca_vehiculo ma ON v.id_marca = ma.id_marca
INNER JOIN color_vehiculo co ON v.id_color = co.id_color
INNER JOIN tipo_vehiculo tv ON v.id_tipo_vehiculo = tv.id_tipo_vehiculo
INNER JOIN usuarios u ON v.id_usuario_propietario = u.id_usuario
INNER JOIN ocupacion_celdas oc ON v.id_vehiculo = oc.id_vehiculo
GROUP BY v.id_vehiculo, v.placa, v.modelo, ma.nombre_marca, co.nombre_color, 
         tv.nombre_tipo, u.nombre_completo, u.celular
ORDER BY total_visitas DESC, horas_totales DESC
LIMIT 20;

SELECT 
    u.codigo_usuario,
    u.nombre_completo AS propietario,
    u.email,
    u.celular,
    COUNT(DISTINCT v.id_vehiculo) AS cantidad_vehiculos,
    COUNT(DISTINCT oc.id_ocupacion) AS total_visitas_todos_vehiculos,
    ROUND(SUM(oc.tiempo_ocupacion_minutos) / 60, 2) AS horas_totales_parqueadero
FROM usuarios u
INNER JOIN vehiculos v ON u.id_usuario = v.id_usuario_propietario
INNER JOIN ocupacion_celdas oc ON v.id_vehiculo = oc.id_vehiculo
GROUP BY u.id_usuario, u.codigo_usuario, u.nombre_completo, u.email, u.celular
ORDER BY total_visitas_todos_vehiculos DESC
LIMIT 10;



SELECT 
    HOUR(m.fecha_hora) AS hora_del_dia,
    COUNT(DISTINCT m.id_movimiento) AS total_movimientos,
    SUM(CASE WHEN tm.nombre_tipo = 'Entrada' THEN 1 ELSE 0 END) AS entradas,
    SUM(CASE WHEN tm.nombre_tipo = 'Salida' THEN 1 ELSE 0 END) AS salidas,
    COUNT(DISTINCT DATE(m.fecha_hora)) AS dias_registrados,
    ROUND(COUNT(DISTINCT m.id_movimiento) / COUNT(DISTINCT DATE(m.fecha_hora)), 2) AS promedio_movimientos_por_dia
FROM movimientos_parqueo m
INNER JOIN tipo_movimiento tm ON m.id_tipo_movimiento = tm.id_tipo_movimiento
GROUP BY HOUR(m.fecha_hora)
ORDER BY promedio_movimientos_por_dia DESC, hora_del_dia;

SELECT 
    DAYNAME(m.fecha_hora) AS dia_semana,
    DAYOFWEEK(m.fecha_hora) AS numero_dia,
    COUNT(DISTINCT m.id_movimiento) AS total_movimientos,
    SUM(CASE WHEN tm.nombre_tipo = 'Entrada' THEN 1 ELSE 0 END) AS total_entradas,
    SUM(CASE WHEN tm.nombre_tipo = 'Salida' THEN 1 ELSE 0 END) AS total_salidas,
    COUNT(DISTINCT DATE(m.fecha_hora)) AS veces_registrado,
    ROUND(COUNT(DISTINCT m.id_movimiento) / COUNT(DISTINCT DATE(m.fecha_hora)), 2) AS promedio_movimientos
FROM movimientos_parqueo m
INNER JOIN tipo_movimiento tm ON m.id_tipo_movimiento = tm.id_tipo_movimiento
GROUP BY DAYNAME(m.fecha_hora), DAYOFWEEK(m.fecha_hora)
ORDER BY promedio_movimientos DESC;

SELECT 
    DATE(oc.fecha_hora_entrada) AS fecha,
    DAYNAME(oc.fecha_hora_entrada) AS dia_semana,
    COUNT(DISTINCT oc.id_celda) AS celdas_ocupadas,
    COUNT(DISTINCT oc.id_vehiculo) AS vehiculos_diferentes,
    (SELECT COUNT(*) FROM celdas_parqueo) AS total_celdas,
    ROUND((COUNT(DISTINCT oc.id_celda) / (SELECT COUNT(*) FROM celdas_parqueo)) * 100, 2) AS porcentaje_ocupacion
FROM ocupacion_celdas oc
WHERE oc.fecha_hora_entrada IS NOT NULL
GROUP BY DATE(oc.fecha_hora_entrada), DAYNAME(oc.fecha_hora_entrada)
ORDER BY celdas_ocupadas DESC, fecha DESC;

SELECT 
    DATE(m.fecha_hora) AS fecha,
    HOUR(m.fecha_hora) AS hora,
    COUNT(DISTINCT CASE WHEN tm.nombre_tipo = 'Entrada' THEN m.id_vehiculo END) AS vehiculos_ingresaron,
    COUNT(DISTINCT CASE WHEN tm.nombre_tipo = 'Salida' THEN m.id_vehiculo END) AS vehiculos_salieron,
    COUNT(DISTINCT m.id_vehiculo) AS vehiculos_movimiento
FROM movimientos_parqueo m
INNER JOIN tipo_movimiento tm ON m.id_tipo_movimiento = tm.id_tipo_movimiento
GROUP BY DATE(m.fecha_hora), HOUR(m.fecha_hora)
ORDER BY vehiculos_movimiento DESC, fecha DESC, hora
LIMIT 20;

