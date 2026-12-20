-- ============================================================================
-- seed-demo-dev.sql  —  Data de DEMO para la base DEV de AviHelp (ref vcbitzupradnikgxrqjo)
-- SOLO INSERT/UPDATE aditivo. No borra nada. No engancharlo al seed automatico.
-- Cada bloque va en su propia transaccion (BEGIN/COMMIT). Correr con ON_ERROR_STOP=1.
-- Valores de estado validados contra los CHECK constraints reales.
-- Referencias entre tablas via row_number() para no hardcodear UUIDs generados.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 0) COSMETICO: renombrar los 12 centros_acopio (solo el nombre) a costas de La Guaira
-- ----------------------------------------------------------------------------
BEGIN;
WITH ord AS (
  SELECT id, row_number() OVER (ORDER BY id) rn FROM centros_acopio
), nombres(rn, nombre) AS (
  VALUES
    (1,'Centro de Acopio La Guaira'),
    (2,'Centro de Acopio Maiquetia'),
    (3,'Centro de Acopio Catia La Mar'),
    (4,'Centro de Acopio Macuto'),
    (5,'Centro de Acopio Caraballeda'),
    (6,'Centro de Acopio Naiguata'),
    (7,'Centro de Acopio Carayaca'),
    (8,'Centro de Acopio El Junko'),
    (9,'Centro de Acopio La Sabana'),
    (10,'Centro de Acopio Chichiriviche de la Costa'),
    (11,'Centro de Acopio Osma'),
    (12,'Centro de Acopio Todasana')
)
UPDATE centros_acopio c SET nombre = n.nombre
FROM ord o JOIN nombres n ON n.rn = o.rn
WHERE c.id = o.id;
COMMIT;

-- ----------------------------------------------------------------------------
-- 1) VOLUNTARIOS (15) — estados mezclados pendiente/activo/inactivo
--    llenando campos nuevos: email, area_interes[], dias_disponibles[],
--    duracion_turno, organizacion_id/nombre, edad, telefono, cedula, otra_habilidad
--    MPPS solo para area salud.
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO voluntarios
  (nombre, cedula, edad, telefono, email, estado_residencia, area_conocimiento,
   especialidad, mpps, disponibilidad, frecuencia, duracion_turno, transporte_propio,
   grupo_sanguineo, estado, area_interes, otra_habilidad, dias_disponibles,
   organizacion_id, organizacion_nombre, centro_id)
VALUES
 ('Dr. Carlos Rangel','V-12876543',41,'0414-1234567','carlos.rangel@avihelp.test','La Guaira','salud',
   'Medicina General','MPPS-58213','manana','semanal','8',true,'O+','activo',
   ARRAY['salud','administrativo'],'Manejo de emergencias', ARRAY['lunes','miercoles','viernes'],
   'def172fd-f9c9-430d-b20e-f49b71f23603','UEE La Guaira','bb2ad715-33c7-4ec1-99ce-dffe22b558e0'),
 ('Lcda. Maria Gomez','V-15234876',35,'0412-2345678','maria.gomez@avihelp.test','Vargas','salud',
   'Enfermeria','MPPS-71209','tarde','semanal','12',false,'A+','activo',
   ARRAY['salud','logistica'],'Primeros auxilios', ARRAY['martes','jueves','sabado'],
   'ad5b7f9c-3a45-421a-9b7d-37934c2b8118','Universidad Maritima del Caribe','f3144884-9381-4047-992b-5f348465470a'),
 ('Jose Perez','V-18765432',28,'0416-3456789','jose.perez@avihelp.test','Miranda','logistica',
   NULL,NULL,'flexible','diaria','8',true,'B+','activo',
   ARRAY['logistica','transporte'],'Manejo de inventario', ARRAY['lunes','martes','miercoles','jueves','viernes'],
   '6b00a8da-052c-4d8b-bff8-a5ab16f5be59','Refugio para abuelos y abuelas','ea069b8e-cca4-426f-9230-115542d6b397'),
 ('Ana Rodriguez','V-20134567',31,'0424-4567890','ana.rodriguez@avihelp.test','Caracas','comunicaciones',
   NULL,NULL,'noche','semanal','5',false,'O-','activo',
   ARRAY['comunicaciones'],'Redes sociales y prensa', ARRAY['viernes','sabado','domingo'],
   '1a530d89-4e0d-4404-b908-a42ea36498e2','UENB 10 de Marzo','eb02f2bb-f652-4770-8403-a8653ebe4ca9'),
 ('Luis Fernandez','V-16543210',44,'0414-5678901','luis.fernandez@avihelp.test','La Guaira','transporte',
   NULL,NULL,'manana','semanal','12',true,'AB+','activo',
   ARRAY['transporte','logistica'],'Chofer de carga pesada', ARRAY['lunes','miercoles','viernes'],
   'a0dbd2ca-30a9-4354-9f91-874ba0b41fc3','Centro de Adiestramiento Naval','6b932f41-ec43-424e-a4be-fa50ba91d1dd'),
 ('Gabriela Marquez','V-22987654',26,'0426-6789012','gabriela.marquez@avihelp.test','Vargas','administrativo',
   NULL,NULL,'tarde','quincenal','5',false,'A-','pendiente',
   ARRAY['administrativo','comunicaciones'],'Contabilidad basica', ARRAY['martes','jueves'],
   'def172fd-f9c9-430d-b20e-f49b71f23603','UEE La Guaira','9d908eeb-16e5-4aaf-9415-63a44bbd592e'),
 ('Dr. Pedro Suarez','V-11234567',49,'0412-7890123','pedro.suarez@avihelp.test','Caracas','salud',
   'Pediatria','MPPS-40876','manana','semanal','8',true,'O+','activo',
   ARRAY['salud'],'Vacunacion infantil', ARRAY['lunes','martes','miercoles'],
   'ad5b7f9c-3a45-421a-9b7d-37934c2b8118','Universidad Maritima del Caribe','62576973-fa3d-407a-96a5-d096d91d746a'),
 ('Carmen Diaz','V-19876543',38,'0416-8901234','carmen.diaz@avihelp.test','Miranda','salud',
   'Bioanalisis','MPPS-63410','flexible','semanal','8',false,'B-','pendiente',
   ARRAY['salud','administrativo'],'Toma de muestras', ARRAY['miercoles','jueves','viernes'],
   '6b00a8da-052c-4d8b-bff8-a5ab16f5be59','Refugio para abuelos y abuelas','c8840b1c-5b54-46c1-baa9-3bed4c39c8a3'),
 ('Miguel Torres','V-17654321',33,'0424-9012345','miguel.torres@avihelp.test','La Guaira','logistica',
   NULL,NULL,'tarde','diaria','12',true,'A+','activo',
   ARRAY['logistica','transporte'],'Coordinacion de despacho', ARRAY['lunes','martes','miercoles','jueves','viernes'],
   '1a530d89-4e0d-4404-b908-a42ea36498e2','UENB 10 de Marzo','a2da1239-5912-48d4-b22a-0755b3da6a2c'),
 ('Valentina Rios','V-24123456',24,'0414-0123456','valentina.rios@avihelp.test','Caracas','comunicaciones',
   NULL,NULL,'noche','quincenal','5',false,'O+','inactivo',
   ARRAY['comunicaciones'],'Diseno grafico', ARRAY['sabado','domingo'],
   'a0dbd2ca-30a9-4354-9f91-874ba0b41fc3','Centro de Adiestramiento Naval','49a88e8b-53fa-4da2-9f34-6f5138f964c3'),
 ('Ricardo Blanco','V-13456789',46,'0412-1122334','ricardo.blanco@avihelp.test','Vargas','transporte',
   NULL,NULL,'manana','semanal','24',true,'B+','activo',
   ARRAY['transporte'],'Mecanica ligera', ARRAY['lunes','jueves','domingo'],
   'def172fd-f9c9-430d-b20e-f49b71f23603','UEE La Guaira','f6d03d8f-4d00-468f-9265-299a35405209'),
 ('Sofia Herrera','V-21345678',29,'0416-2233445','sofia.herrera@avihelp.test','Miranda','administrativo',
   NULL,NULL,'tarde','semanal','8',false,'AB-','pendiente',
   ARRAY['administrativo'],'Gestion de datos', ARRAY['martes','miercoles','jueves'],
   'ad5b7f9c-3a45-421a-9b7d-37934c2b8118','Universidad Maritima del Caribe','ee285d41-1fa1-47ea-ae66-4d9beda25e6d'),
 ('Dra. Isabel Mendoza','V-14567890',43,'0424-3344556','isabel.mendoza@avihelp.test','Caracas','salud',
   'Ginecologia','MPPS-52098','manana','semanal','12',true,'A+','activo',
   ARRAY['salud'],'Control prenatal', ARRAY['lunes','miercoles','viernes'],
   '6b00a8da-052c-4d8b-bff8-a5ab16f5be59','Refugio para abuelos y abuelas','bb2ad715-33c7-4ec1-99ce-dffe22b558e0'),
 ('Jorge Castillo','V-18901234',37,'0414-4455667','jorge.castillo@avihelp.test','La Guaira','logistica',
   NULL,NULL,'flexible','quincenal','8',false,'O+','inactivo',
   ARRAY['logistica'],'Almacen y picking', ARRAY['jueves','viernes'],
   '1a530d89-4e0d-4404-b908-a42ea36498e2','UENB 10 de Marzo','f3144884-9381-4047-992b-5f348465470a'),
 ('Daniela Ortega','V-23456789',27,'0416-5566778','daniela.ortega@avihelp.test','Vargas','comunicaciones',
   NULL,NULL,'tarde','semanal','5',false,'B+','pendiente',
   ARRAY['comunicaciones','administrativo'],'Community manager', ARRAY['martes','jueves','sabado'],
   'a0dbd2ca-30a9-4354-9f91-874ba0b41fc3','Centro de Adiestramiento Naval','ea069b8e-cca4-426f-9230-115542d6b397');
COMMIT;

-- ----------------------------------------------------------------------------
-- 2) SOLICITUDES (10) — estados variados; slug unico; fuente valida
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO solicitudes (slug, titulo, descripcion, hospital_id, estado, fuente, created_by)
VALUES
 ('jm-rios-emergencia-pediatrica-2026','Emergencia pediatrica: insumos criticos','Faltan insumos criticos en emergencia pediatrica.','85e852a8-1803-4cd2-b708-b1db34ec0f51','en_progreso','manual','752d347e-f0d8-4a4c-a9ad-ac937f3a2e72'),
 ('luciani-quirofano-julio-2026','Reposicion de quirofano','Reposicion de material quirurgico agotado.','682ee4c2-202d-4b25-81e1-384ce4e8274f','abierta','manual','82f8417b-d042-4959-98ba-b011415de254'),
 ('huc-medicinas-esenciales-2026','Medicinas esenciales agotadas','Medicinas esenciales de uso diario agotadas.','b7cae288-d24b-479a-8dbe-aaf3378e6a4b','en_progreso','manual','752d347e-f0d8-4a4c-a9ad-ac937f3a2e72'),
 ('maternidad-palacios-neonatal-2026','Area neonatal: panales y formula','El area neonatal requiere insumos basicos.','787e20e3-a486-4fe9-8a1b-285526612bfc','abierta','manual','82f8417b-d042-4959-98ba-b011415de254'),
 ('perez-carreno-traumatologia-2026','Traumatologia: yesos e insumos','Traumatologia sin material de inmovilizacion.','d918426b-bcbd-4bc8-868e-f466d034481d','cubierta','manual','5233416a-316c-4796-aa16-dfe7f950de31'),
 ('caricuao-antibioticos-2026','Antibioticos pediatricos','Se agotaron antibioticos pediatricos.','27fe6f72-76e0-49e2-b4fa-04f682980c69','abierta','url','752d347e-f0d8-4a4c-a9ad-ac937f3a2e72'),
 ('militar-arvelo-oxigeno-2026','Oxigeno y respiratorio','Alta demanda de soporte respiratorio.','eb83b377-312c-48cb-aa57-5e4fe2ca1200','en_progreso','manual','82f8417b-d042-4959-98ba-b011415de254'),
 ('vargas-laboratorio-2026','Reactivos de laboratorio','Laboratorio sin reactivos para procesar muestras.','48593e81-1e66-43ff-957e-cd2628c65075','abierta','manual','5233416a-316c-4796-aa16-dfe7f950de31'),
 ('lidice-higiene-2026','Higiene y limpieza hospitalaria','Insumos de limpieza y bioseguridad.','eaf39961-58f2-43a9-9dd9-28d3967c2e8b','cubierta','manual','82f8417b-d042-4959-98ba-b011415de254'),
 ('algodonal-nebulizadores-2026','Neumologia: nebulizadores','Servicio de neumologia sin equipos.','c30617f8-410e-422f-b507-2c08b8592695','cerrada','manual','5233416a-316c-4796-aa16-dfe7f950de31');
COMMIT;

-- ----------------------------------------------------------------------------
-- 3) INSUMOS (~44) — 3-6 por solicitud; prioridad/estado/area variados
--    cantidad_en_camino y cantidad_recibida coherentes con el estado
--    (solicitado: 0/0; en_transito: en_camino>0; entregado/cubierto: recibida>0)
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO insumos
  (hospital_id, solicitud_id, nombre, cantidad, unidad, prioridad, estado, area,
   fuente, cantidad_en_camino, cantidad_recibida, para_que_sirve)
SELECT s.hospital_id, s.id, v.nombre, v.cantidad, v.unidad, v.prioridad, v.estado, v.area,
       v.fuente, v.en_camino, v.recibida, v.para_que
FROM (VALUES
  -- Sol1 JM Rios (en_progreso) 6
  ('jm-rios-emergencia-pediatrica-2026','Paracetamol pediatrico jarabe',200,'frascos','critica','en_transito','Farmacia','manual',50,0,'Control de fiebre en ninos'),
  ('jm-rios-emergencia-pediatrica-2026','Amoxicilina suspension',150,'frascos','alta','solicitado','Farmacia','manual',0,0,'Antibiotico pediatrico'),
  ('jm-rios-emergencia-pediatrica-2026','Sondas nasogastricas',100,'unidades','alta','en_transito','Emergencia','manual',40,0,'Alimentacion enteral'),
  ('jm-rios-emergencia-pediatrica-2026','Guantes esteriles',500,'cajas','media','entregado','Emergencia','import',0,500,'Bioseguridad'),
  ('jm-rios-emergencia-pediatrica-2026','Suero fisiologico 500ml',300,'bolsas','critica','cubierto','Emergencia','manual',0,280,'Hidratacion'),
  ('jm-rios-emergencia-pediatrica-2026','Termometros digitales',30,'unidades','baja','solicitado','Emergencia','manual',0,0,'Medicion de temperatura'),
  -- Sol2 Luciani (abierta) 5
  ('luciani-quirofano-julio-2026','Suturas quirurgicas',200,'cajas','alta','solicitado','Quirofano','manual',0,0,'Cierre de heridas'),
  ('luciani-quirofano-julio-2026','Bisturies desechables',300,'unidades','media','solicitado','Quirofano','manual',0,0,'Cirugia'),
  ('luciani-quirofano-julio-2026','Gasas esteriles',1000,'paquetes','alta','en_transito','Quirofano','manual',200,0,'Curaciones'),
  ('luciani-quirofano-julio-2026','Anestesicos locales',80,'ampollas','critica','solicitado','Quirofano','manual',0,0,'Anestesia'),
  ('luciani-quirofano-julio-2026','Campos quirurgicos esteriles',250,'unidades','media','solicitado','Quirofano','manual',0,0,'Asepsia quirurgica'),
  -- Sol3 HUC (en_progreso) 5
  ('huc-medicinas-esenciales-2026','Insulina NPH',120,'viales','critica','en_transito','Farmacia','manual',30,0,'Diabetes'),
  ('huc-medicinas-esenciales-2026','Enalapril 10mg',500,'tabletas','media','entregado','Farmacia','import',0,500,'Hipertension'),
  ('huc-medicinas-esenciales-2026','Metformina 850mg',600,'tabletas','media','cubierto','Farmacia','manual',0,600,'Diabetes'),
  ('huc-medicinas-esenciales-2026','Omeprazol 40mg',400,'viales','alta','solicitado','Farmacia','manual',0,0,'Gastrico'),
  ('huc-medicinas-esenciales-2026','Heparina sodica',90,'ampollas','alta','cancelado','Farmacia','manual',0,0,'Anticoagulante'),
  -- Sol4 Maternidad (abierta) 4
  ('maternidad-palacios-neonatal-2026','Panales recien nacido',800,'unidades','alta','solicitado','Neonatal','manual',0,0,'Higiene neonatal'),
  ('maternidad-palacios-neonatal-2026','Formula lactea infantil',150,'latas','critica','en_transito','Neonatal','manual',60,0,'Nutricion infantil'),
  ('maternidad-palacios-neonatal-2026','Incubadora portatil',2,'unidades','critica','solicitado','Neonatal','manual',0,0,'Cuidado de prematuros'),
  ('maternidad-palacios-neonatal-2026','Toallas humedas',300,'paquetes','baja','entregado','Neonatal','import',0,300,'Higiene'),
  -- Sol5 Perez Carreno (cubierta) 4
  ('perez-carreno-traumatologia-2026','Yeso ortopedico',200,'rollos','alta','entregado','Traumatologia','manual',0,200,'Inmovilizacion'),
  ('perez-carreno-traumatologia-2026','Ferulas de aluminio',150,'unidades','media','cubierto','Traumatologia','manual',0,150,'Inmovilizacion'),
  ('perez-carreno-traumatologia-2026','Vendas elasticas',400,'unidades','media','entregado','Traumatologia','import',0,400,'Vendaje'),
  ('perez-carreno-traumatologia-2026','Analgesicos IV',100,'ampollas','alta','cubierto','Traumatologia','manual',0,100,'Manejo de dolor'),
  -- Sol6 Caricuao (abierta) 5
  ('caricuao-antibioticos-2026','Ceftriaxona 1g',200,'viales','critica','solicitado','Farmacia','scraper',0,0,'Antibiotico'),
  ('caricuao-antibioticos-2026','Azitromicina suspension',120,'frascos','alta','en_transito','Farmacia','manual',40,0,'Antibiotico'),
  ('caricuao-antibioticos-2026','Jeringas 5ml',1000,'unidades','media','solicitado','Enfermeria','manual',0,0,'Administracion de medicamentos'),
  ('caricuao-antibioticos-2026','Paracetamol IV',150,'ampollas','alta','en_transito','Farmacia','manual',30,0,'Analgesia'),
  ('caricuao-antibioticos-2026','Suero glucosado 5%',200,'bolsas','media','solicitado','Enfermeria','manual',0,0,'Hidratacion'),
  -- Sol7 Militar Arvelo (en_progreso) 4
  ('militar-arvelo-oxigeno-2026','Balon de oxigeno',20,'unidades','critica','en_transito','Neumologia','manual',5,0,'Soporte respiratorio'),
  ('militar-arvelo-oxigeno-2026','Mascarillas de oxigeno',200,'unidades','alta','solicitado','Neumologia','manual',0,0,'Oxigenoterapia'),
  ('militar-arvelo-oxigeno-2026','Nebulizadores',30,'unidades','media','entregado','Neumologia','import',0,30,'Tratamiento respiratorio'),
  ('militar-arvelo-oxigeno-2026','Canulas nasales',150,'unidades','media','solicitado','Neumologia','manual',0,0,'Oxigenoterapia'),
  -- Sol8 Vargas (abierta) 5
  ('vargas-laboratorio-2026','Reactivos hematologia',50,'kits','alta','solicitado','Laboratorio','manual',0,0,'Analisis de sangre'),
  ('vargas-laboratorio-2026','Tubos de ensayo al vacio',2000,'unidades','media','en_transito','Laboratorio','manual',500,0,'Toma de muestras'),
  ('vargas-laboratorio-2026','Tiras de glicemia',300,'cajas','alta','solicitado','Laboratorio','manual',0,0,'Medicion de glucosa'),
  ('vargas-laboratorio-2026','Alcohol isopropilico',100,'litros','baja','entregado','Laboratorio','import',0,100,'Desinfeccion'),
  ('vargas-laboratorio-2026','Guantes de nitrilo',800,'cajas','media','en_transito','Laboratorio','manual',100,0,'Bioseguridad'),
  -- Sol9 Lidice (cubierta) 3
  ('lidice-higiene-2026','Cloro concentrado',200,'litros','media','entregado','Higiene','manual',0,200,'Limpieza y desinfeccion'),
  ('lidice-higiene-2026','Jabon antibacterial',300,'litros','media','cubierto','Higiene','manual',0,300,'Higiene de manos'),
  ('lidice-higiene-2026','Bolsas rojas de desechos',1000,'unidades','alta','entregado','Higiene','import',0,1000,'Manejo de desechos'),
  -- Sol10 Algodonal (cerrada) 3
  ('algodonal-nebulizadores-2026','Nebulizadores ultrasonicos',15,'unidades','media','entregado','Neumologia','manual',0,15,'Tratamiento respiratorio'),
  ('algodonal-nebulizadores-2026','Salbutamol inhalador',200,'unidades','alta','entregado','Neumologia','import',0,200,'Broncodilatador'),
  ('algodonal-nebulizadores-2026','Aminofilina ampollas',100,'ampollas','media','cancelado','Neumologia','manual',0,0,'Broncodilatador')
) AS v(sslug, nombre, cantidad, unidad, prioridad, estado, area, fuente, en_camino, recibida, para_que)
JOIN solicitudes s ON s.slug = v.sslug;
COMMIT;

-- ----------------------------------------------------------------------------
-- 4) DONANTES (12)
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO donantes
  (id_fiscal_prefijo, id_fiscal_numero, nombre, apellido, razon_social, cedula, edad,
   telefono, whatsapp_prefijo, whatsapp_numero, ong_nombre)
VALUES
 ('V','12345678','Roberto','Alcala',NULL,'V-12345678',52,'0414-1000001','0414','1000001',NULL),
 ('V','23456789','Lucia','Betancourt',NULL,'V-23456789',44,'0412-1000002','0412','1000002',NULL),
 ('J','30123456','','','Farmacia San Rafael C.A.',NULL,NULL,'0212-5551001','0212','5551001',NULL),
 ('J','30234567','','','Distribuidora Medica del Litoral',NULL,NULL,'0212-5551002','0212','5551002',NULL),
 ('V','34567890','Andres','Colmenares',NULL,'V-34567890',39,'0416-1000003','0416','1000003',NULL),
 ('V','45678901','Patricia','Delgado',NULL,'V-45678901',48,'0424-1000004','0424','1000004',NULL),
 ('J','30345678','','','Supermercados Central C.A.',NULL,NULL,'0212-5551003','0212','5551003',NULL),
 ('G','20001234','','','Alcaldia de Vargas',NULL,NULL,'0212-5551004','0212','5551004',NULL),
 ('V','56789012','Elena','Guerrero',NULL,'V-56789012',33,'0414-1000005','0414','1000005','Rotary Club La Guaira'),
 ('V','67890123','Francisco','Hidalgo',NULL,'V-67890123',57,'0412-1000006','0412','1000006',NULL),
 ('E','81234567','Marco','Rossi',NULL,'E-81234567',61,'0416-1000007','0416','1000007','Fundacion Solidaria'),
 ('J','30456789','','','Laboratorios Vargas S.A.',NULL,NULL,'0212-5551005','0212','5551005',NULL);
COMMIT;

-- ----------------------------------------------------------------------------
-- 5) CAMIONES (6) + CAMIONEROS (6) — centro_id ciclando por los 12 centros
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO camiones (placa, modelo, capacidad, capacidad_unidad, centro_id, activo, notas)
SELECT v.placa, v.modelo, v.capacidad, v.unidad, c.centro_id, v.activo, v.notas
FROM (VALUES
  (1,'AC123BD','Ford Cargo 815',3500,'kg',true,'Camion principal de reparto'),
  (2,'AD456CE','Chevrolet NPR',2500,'kg',true,'Ruta costa este'),
  (3,'AE789DF','Iveco Daily',1800,'kg',true,'Reparto urbano ligero'),
  (4,'AF012EG','Mitsubishi Canter',3000,'kg',true,'Ruta Catia La Mar'),
  (5,'AG345FH','Ford F-350',1500,'kg',false,'En mantenimiento'),
  (6,'AH678GI','Hino 300',4000,'kg',true,'Carga pesada refrigerada')
) AS v(idx, placa, modelo, capacidad, unidad, activo, notas)
JOIN (SELECT id AS centro_id, row_number() OVER (ORDER BY id) rn FROM centros_acopio) c ON c.rn = v.idx;

INSERT INTO camioneros (nombre, telefono, licencia, centro_id, activo)
SELECT v.nombre, v.telefono, v.licencia, c.centro_id, v.activo
FROM (VALUES
  (1,'Wilmer Aguilar','0414-2000001','5ta-A-118273',true),
  (2,'Ramon Belisario','0412-2000002','5ta-B-224981',true),
  (3,'Douglas Camacho','0416-2000003','4ta-A-337612',true),
  (4,'Nelson Duran','0424-2000004','5ta-A-449028',true),
  (5,'Oswaldo Estevez','0414-2000005','5ta-B-551439',false),
  (6,'Yorman Figueroa','0412-2000006','4ta-A-663270',true)
) AS v(idx, nombre, telefono, licencia, activo)
JOIN (SELECT id AS centro_id, row_number() OVER (ORDER BY id) rn FROM centros_acopio) c ON c.rn = v.idx;
COMMIT;

-- ----------------------------------------------------------------------------
-- 6) CUENTAS (+2) + GASTOS (12) — moneda USD/VES; tipo ingreso/egreso; monto>0
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO cuentas (nombre, banco, moneda, numero, titular, saldo_inicial, activo)
VALUES
 ('Cuenta Operativa USD','Banesco Panama','USD','0134-0001-0001','Fundacion AviHelp',5000,true),
 ('Cuenta Bolivares','Banco de Venezuela','VES','0102-0002-0002','Fundacion AviHelp',150000,true);

INSERT INTO gastos (cuenta_id, tipo, concepto, monto, moneda, categoria_id, referencia, fecha)
SELECT c.cuenta_id, v.tipo, v.concepto, v.monto, v.moneda, v.categoria_id::uuid, v.referencia, v.fecha
FROM (VALUES
  (1,'egreso','Combustible camion AC123BD',120.00,'USD','334eadcd-ddf6-4bf2-8233-3a3abd10b97f','FACT-0001','2026-07-02'::date),
  (1,'egreso','Compra de guantes esteriles',340.00,'USD','334eadcd-ddf6-4bf2-8233-3a3abd10b97f','FACT-0002','2026-07-05'::date),
  (2,'ingreso','Donacion monetaria particular',80.00,'USD',NULL,'DON-0001','2026-07-06'::date),
  (1,'egreso','Mantenimiento camion Ford F-350',210.50,'USD',NULL,'FACT-0003','2026-07-08'::date),
  (2,'egreso','Alquiler galpon de acopio',15000.00,'VES','fc39ddef-ce1a-4aa0-a007-2a6937c0e2e6','FACT-0004','2026-07-10'::date),
  (1,'egreso','Compra de suero fisiologico',450.00,'USD','334eadcd-ddf6-4bf2-8233-3a3abd10b97f','FACT-0005','2026-07-12'::date),
  (2,'ingreso','Aporte empresa aliada',500.00,'USD',NULL,'DON-0002','2026-07-14'::date),
  (2,'egreso','Servicios (luz y agua) galpon',8000.00,'VES',NULL,'FACT-0006','2026-07-15'::date),
  (1,'egreso','Panales y formula infantil',620.00,'USD','e2cb8593-2cab-4181-8f74-d62816a702ab','FACT-0007','2026-07-17'::date),
  (2,'egreso','Productos de limpieza',5500.00,'VES','fce64ed4-7be6-4828-b116-df69e78a71b3','FACT-0008','2026-07-18'::date),
  (1,'egreso','Viaticos voluntarios jornada',90.00,'USD',NULL,'FACT-0009','2026-07-20'::date),
  (2,'ingreso','Colecta comunitaria',250.00,'USD',NULL,'DON-0003','2026-07-22'::date)
) AS v(idx, tipo, concepto, monto, moneda, categoria_id, referencia, fecha)
JOIN (SELECT id AS cuenta_id, row_number() OVER (ORDER BY created_at) rn FROM cuentas WHERE nombre IN ('Cuenta Operativa USD','Cuenta Bolivares')) c ON c.rn = v.idx;
COMMIT;

-- ----------------------------------------------------------------------------
-- 7) RECEPTORES (6) — prioridad alta/media/baja
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO receptores
  (id_fiscal_prefijo, id_fiscal_numero, nombre, razon_social, whatsapp_prefijo, whatsapp_numero,
   ubicacion_estado, ubicacion_direccion, gps_lat, gps_lng, tamano_personas, prioridad,
   responsable_nombre, responsable_correo, responsable_whatsapp)
VALUES
 ('J','40011122','Refugio Costa Azul','Refugio Costa Azul A.C.','0414','3000001','La Guaira','Av. Soublette, Maiquetia',10.5987,-66.9812,120,'alta','Marta Sanchez','marta.sanchez@refugio.test','0414-3000001'),
 ('J','40022233','Comedor Comunitario Macuto','Comedor Macuto','0412','3000002','La Guaira','Calle Real de Macuto',10.6103,-66.8901,85,'alta','Pedro Linares','pedro.linares@refugio.test','0412-3000002'),
 ('V','75001234','Casa Hogar San Jose',NULL,'0416','3000003','La Guaira','Sector Catia La Mar',10.5934,-67.0321,45,'media','Rosa Marquez','rosa.marquez@refugio.test','0416-3000003'),
 ('G','20005678','Alcaldia - Damnificados',NULL,'0212','3000004','La Guaira','Caraballeda centro',10.6120,-66.8510,200,'alta','Oficina de Gestion de Riesgo','riesgo@alcaldia.test','0212-3000004'),
 ('J','40033344','Fundacion Manos Unidas','Manos Unidas Vargas','0424','3000005','La Guaira','Naiguata',10.6210,-66.7480,60,'media','Luis Bravo','luis.bravo@refugio.test','0424-3000005'),
 ('V','75005678','Iglesia Corazon de Maria',NULL,'0414','3000006','La Guaira','La Sabana',10.6340,-66.4210,30,'baja','Hna. Teresa Gil','teresa.gil@refugio.test','0414-3000006');
COMMIT;

-- ----------------------------------------------------------------------------
-- 8) DONACIONES (15) — insumo por row_number; centro ciclado; estados variados
--    (registrada/en_camino/recibido/cancelado). cantidad>0.
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO donaciones
  (insumo_id, centro_id, donante_nombre, donante_telefono, donante_email, cantidad, estado)
SELECT i.insumo_id, c.centro_id, v.donante_nombre, v.donante_telefono, v.donante_email, v.cantidad, v.estado
FROM (VALUES
  (1,1,'Farmacia San Rafael C.A.','0212-5551001','contacto@sanrafael.test',100,'recibido'),
  (2,2,'Roberto Alcala','0414-1000001','roberto.alcala@donante.test',50,'en_camino'),
  (3,3,'Distribuidora Medica del Litoral','0212-5551002','ventas@dmedica.test',40,'en_camino'),
  (4,4,'Supermercados Central C.A.','0212-5551003','rse@central.test',500,'recibido'),
  (5,5,'Lucia Betancourt','0412-1000002','lucia.b@donante.test',280,'recibido'),
  (6,6,'Rotary Club La Guaira','0414-1000005','rotary@laguaira.test',30,'registrada'),
  (7,7,'Laboratorios Vargas S.A.','0212-5551005','donaciones@labvargas.test',80,'registrada'),
  (8,8,'Andres Colmenares','0416-1000003','andres.c@donante.test',120,'cancelado'),
  (9,9,'Fundacion Solidaria','0416-1000007','info@fsolidaria.test',200,'en_camino'),
  (10,10,'Patricia Delgado','0424-1000004','patricia.d@donante.test',60,'registrada'),
  (11,11,'Alcaldia de Vargas','0212-5551004','donaciones@alcaldiavargas.test',150,'recibido'),
  (12,12,'Francisco Hidalgo','0412-1000006','francisco.h@donante.test',100,'en_camino'),
  (13,1,'Elena Guerrero','0414-1000005','elena.g@donante.test',30,'registrada'),
  (14,2,'Marco Rossi','0416-1000007','marco.rossi@donante.test',200,'recibido'),
  (15,3,'Supermercados Central C.A.','0212-5551003','rse@central.test',60,'registrada')
) AS v(insumo_rn, centro_idx, donante_nombre, donante_telefono, donante_email, cantidad, estado)
JOIN (SELECT id AS insumo_id, row_number() OVER (ORDER BY id) rn FROM insumos) i ON i.rn = v.insumo_rn
JOIN (SELECT id AS centro_id, row_number() OVER (ORDER BY id) rn FROM centros_acopio) c ON c.rn = v.centro_idx;
COMMIT;

-- ----------------------------------------------------------------------------
-- 9) OFERTAS (8) — tipo insumo_fisico/personal_humano; estatus variados
--    refugio_id = hospital tipo refugio; insumo_id por row_number
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO ofertas
  (tipo, descripcion, cantidad, ubicacion_actual, contacto_nombre, contacto_telefono, estatus,
   refugio_id, codigo, presentacion, unidad, area, vencimiento, insumo_id)
SELECT v.tipo, v.descripcion, v.cantidad, v.ubicacion_actual, v.contacto_nombre, v.contacto_telefono,
       v.estatus, v.refugio_id::uuid, v.codigo, v.presentacion, v.unidad, v.area, v.vencimiento, i.insumo_id
FROM (VALUES
  (1,'insumo_fisico','Lote de guantes esteriles disponible',300,'Maiquetia','Farmacia San Rafael','0212-5551001','disponible','def172fd-f9c9-430d-b20e-f49b71f23603','OFE-0001','Caja x100','cajas','Emergencia','2027-06-30'::date),
  (2,'insumo_fisico','Suero fisiologico donado',150,'Catia La Mar','Distribuidora Medica','0212-5551002','reservado','ad5b7f9c-3a45-421a-9b7d-37934c2b8118','OFE-0002','Bolsa 500ml','bolsas','Emergencia','2026-12-31'::date),
  (3,'insumo_fisico','Antibioticos proximos a vencer',80,'La Guaira','Laboratorios Vargas','0212-5551005','disponible','6b00a8da-052c-4d8b-bff8-a5ab16f5be59','OFE-0003','Vial','viales','Farmacia','2026-09-15'::date),
  (4,'personal_humano','Equipo de 3 enfermeras voluntarias',3,'Caracas','Cruz Roja Venezolana','0212-5559999','disponible','1a530d89-4e0d-4404-b908-a42ea36498e2','OFE-0004',NULL,'personas','Salud',NULL),
  (5,'insumo_fisico','Panales infantiles donados',400,'Maiquetia','Supermercados Central','0212-5551003','entregado','a0dbd2ca-30a9-4354-9f91-874ba0b41fc3','OFE-0005','Paquete x40','paquetes','Neonatal','2028-01-01'::date),
  (6,'insumo_fisico','Nebulizadores en buen estado',10,'Caraballeda','Fundacion Solidaria','0416-1000007','disponible','def172fd-f9c9-430d-b20e-f49b71f23603','OFE-0006','Unidad','unidades','Neumologia',NULL),
  (7,'insumo_fisico','Formula lactea infantil',100,'Naiguata','Rotary Club La Guaira','0414-1000005','reservado','ad5b7f9c-3a45-421a-9b7d-37934c2b8118','OFE-0007','Lata 400g','latas','Neonatal','2027-03-01'::date),
  (8,'insumo_fisico','Cloro y desinfectantes',200,'La Sabana','Alcaldia de Vargas','0212-5551004','cancelado','6b00a8da-052c-4d8b-bff8-a5ab16f5be59','OFE-0008','Galon','litros','Higiene','2027-01-01'::date)
) AS v(insumo_rn, tipo, descripcion, cantidad, ubicacion_actual, contacto_nombre, contacto_telefono, estatus, refugio_id, codigo, presentacion, unidad, area, vencimiento)
JOIN (SELECT id AS insumo_id, row_number() OVER (ORDER BY id) rn FROM insumos) i ON i.rn = v.insumo_rn;
COMMIT;

-- ----------------------------------------------------------------------------
-- 10) INGRESOS (6) — donante por row_number; centro ciclado; categorias text[]
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO ingresos (donante_id, centro_id, categorias, detalle, created_by)
SELECT d.donante_id, c.centro_id, v.categorias, v.detalle, v.created_by
FROM (VALUES
  (1,1,ARRAY['Medicinas e Insumos'],'Ingreso de lote de medicinas revisado en recepcion','82f8417b-d042-4959-98ba-b011415de254'::uuid),
  (2,2,ARRAY['Alimentos','Higiene personal'],'Alimentos no perecederos y kits de higiene','5233416a-316c-4796-aa16-dfe7f950de31'::uuid),
  (3,3,ARRAY['Medicinas e Insumos'],'Donacion de farmacia, pendiente inspeccion','82f8417b-d042-4959-98ba-b011415de254'::uuid),
  (4,4,ARRAY['Mobiliario','Ropa'],'Camas plegables y ropa de cama','563bcc3c-cab8-4a16-96cc-848f2fa504ec'::uuid),
  (5,5,ARRAY['Alimentos'],'Cajas CLAP y agua potable','5233416a-316c-4796-aa16-dfe7f950de31'::uuid),
  (6,6,ARRAY['Higiene personal','Recreacion'],'Kits de higiene y material de recreacion infantil','82f8417b-d042-4959-98ba-b011415de254'::uuid)
) AS v(donante_rn, centro_idx, categorias, detalle, created_by)
JOIN (SELECT id AS donante_id, row_number() OVER (ORDER BY id) rn FROM donantes) d ON d.rn = v.donante_rn
JOIN (SELECT id AS centro_id, row_number() OVER (ORDER BY id) rn FROM centros_acopio) c ON c.rn = v.centro_idx;
COMMIT;

-- ----------------------------------------------------------------------------
-- 11) INVENTARIO (30) — categoria + centro; estatus variados; vencimientos
--     (algunos vencidos, algunos proximos); donante e ingreso opcionales
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO inventario
  (categoria_id, centro_id, nombre, descripcion, cantidad, unidad, presentacion,
   por_presentacion, cantidad_presentaciones, estatus, vencimiento,
   inspeccionado_por_nombre, inspeccionado_por_rol, inspeccionado_at)
SELECT v.categoria_id::uuid, c.centro_id, v.nombre, v.descripcion, v.cantidad, v.unidad, v.presentacion,
       v.por_pres, v.cant_pres, v.estatus, v.vencimiento, v.insp_nombre, v.insp_rol, v.insp_at
FROM (VALUES
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',1,'Paracetamol 500mg','Analgesico y antipiretico',4800,'tabletas','Caja x100',100,48,'disponible','2027-05-31'::date,'Ana Rodriguez','coordinador','2026-07-10 09:00-04'::timestamptz),
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',2,'Amoxicilina 500mg','Antibiotico',3000,'capsulas','Caja x50',50,60,'disponible','2027-02-28'::date,'Carmen Diaz','inspector','2026-07-11 10:00-04'::timestamptz),
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',3,'Suero fisiologico 500ml','Solucion salina',600,'bolsas','Bolsa',1,600,'disponible','2026-08-15'::date,'Ana Rodriguez','coordinador','2026-07-12 11:00-04'::timestamptz),
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',4,'Ibuprofeno 400mg','Antiinflamatorio',2000,'tabletas','Caja x20',20,100,'por_revisar',NULL,NULL,NULL,NULL),
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',5,'Insulina NPH','Cadena de frio, refrigerado',50,'viales','Vial 10ml',1,50,'disponible','2026-08-05'::date,'Dr. Carlos Rangel','medico','2026-07-13 08:30-04'::timestamptz),
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',6,'Guantes esteriles talla M','Bioseguridad',10000,'unidades','Caja x100',100,100,'disponible','2028-01-01'::date,'Miguel Torres','almacen','2026-07-09 14:00-04'::timestamptz),
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',7,'Jeringas 5ml','Descartables',5000,'unidades','Bolsa x100',100,50,'disponible','2029-06-30'::date,NULL,NULL,NULL),
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',8,'Gasas esteriles','Curaciones',8000,'unidades','Paquete x10',10,800,'disponible','2028-04-30'::date,NULL,NULL,NULL),
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',9,'Vitamina C 1g','Vencido, retirar',1200,'tabletas','Caja x30',30,40,'danado','2026-06-01'::date,'Carmen Diaz','inspector','2026-07-14 09:15-04'::timestamptz),
  ('334eadcd-ddf6-4bf2-8233-3a3abd10b97f',10,'Solucion antiseptica','Frascos con fuga',25,'litros','Galon',1,25,'rechazado','2027-07-01'::date,'Miguel Torres','almacen','2026-07-14 15:00-04'::timestamptz),
  ('e2cb8593-2cab-4181-8f74-d62816a702ab',1,'Arroz blanco','Grano seco',500,'kg','Saco 25kg',25,20,'disponible','2027-09-30'::date,'Jose Perez','almacen','2026-07-08 10:00-04'::timestamptz),
  ('e2cb8593-2cab-4181-8f74-d62816a702ab',2,'Harina de maiz precocida','Alimento basico',480,'kg','Paquete 1kg',1,480,'disponible','2027-01-31'::date,NULL,NULL,NULL),
  ('e2cb8593-2cab-4181-8f74-d62816a702ab',3,'Aceite vegetal','Comestible',200,'litros','Botella 1L',1,200,'disponible','2027-03-15'::date,NULL,NULL,NULL),
  ('e2cb8593-2cab-4181-8f74-d62816a702ab',4,'Atun enlatado','Proteina',1200,'latas','Caja x24',24,50,'disponible','2028-08-31'::date,'Jose Perez','almacen','2026-07-08 10:30-04'::timestamptz),
  ('e2cb8593-2cab-4181-8f74-d62816a702ab',5,'Leche en polvo','Vence pronto',96,'kg','Lata 900g',1,96,'disponible','2026-08-20'::date,NULL,NULL,NULL),
  ('e2cb8593-2cab-4181-8f74-d62816a702ab',6,'Pasta larga','Alimento basico',300,'kg','Paquete 500g',1,600,'por_revisar',NULL,NULL,NULL,NULL),
  ('e2cb8593-2cab-4181-8f74-d62816a702ab',7,'Caraotas negras','Leguminosa',400,'kg','Saco 10kg',10,40,'disponible','2027-11-30'::date,NULL,NULL,NULL),
  ('e2cb8593-2cab-4181-8f74-d62816a702ab',8,'Agua potable','Botellones',300,'unidades','Botellon 20L',20,15,'disponible','2026-12-31'::date,NULL,NULL,NULL),
  ('fce64ed4-7be6-4828-b116-df69e78a71b3',9,'Jabon de bano','Higiene personal',2000,'unidades','Caja x48',48,42,'disponible','2029-01-01'::date,NULL,NULL,NULL),
  ('fce64ed4-7be6-4828-b116-df69e78a71b3',10,'Panales adulto talla G','Incontinencia',1600,'unidades','Paquete x16',16,100,'disponible','2028-06-30'::date,NULL,NULL,NULL),
  ('fce64ed4-7be6-4828-b116-df69e78a71b3',11,'Toallas sanitarias','Higiene femenina',3000,'unidades','Paquete x10',10,300,'disponible','2029-03-31'::date,NULL,NULL,NULL),
  ('fce64ed4-7be6-4828-b116-df69e78a71b3',12,'Pasta dental','Higiene bucal',1500,'unidades','Caja x12',12,125,'por_revisar',NULL,NULL,NULL,NULL),
  ('fce64ed4-7be6-4828-b116-df69e78a71b3',1,'Cloro','Desinfectante',400,'litros','Galon 4L',4,100,'disponible','2027-05-01'::date,NULL,NULL,NULL),
  ('e07e2d3a-51c6-45c9-a105-a61bd73811d3',2,'Franelas talla M','Ropa adulto',800,'unidades','Bulto x50',50,16,'disponible',NULL,NULL,NULL,NULL),
  ('e07e2d3a-51c6-45c9-a105-a61bd73811d3',3,'Cobijas','Abrigo',300,'unidades','Fardo x10',10,30,'disponible',NULL,'Sofia Herrera','almacen','2026-07-16 12:00-04'::timestamptz),
  ('e07e2d3a-51c6-45c9-a105-a61bd73811d3',4,'Zapatos deportivos surtidos','Calzado usado en revision',200,'pares','Bulto x20',20,10,'por_revisar',NULL,NULL,NULL,NULL),
  ('fc39ddef-ce1a-4aa0-a007-2a6937c0e2e6',5,'Camas plegables','Mobiliario refugio',60,'unidades','Unidad',1,60,'en_entrega',NULL,'Miguel Torres','almacen','2026-07-17 09:00-04'::timestamptz),
  ('fc39ddef-ce1a-4aa0-a007-2a6937c0e2e6',6,'Colchonetas','Descanso',150,'unidades','Unidad',1,150,'disponible',NULL,NULL,NULL,NULL),
  ('cfdf3362-ffb7-45d9-b93e-da70af777509',7,'Kits escolares','Utiles para ninos',250,'unidades','Caja x25',25,10,'disponible',NULL,NULL,NULL,NULL),
  ('cfdf3362-ffb7-45d9-b93e-da70af777509',8,'Juegos de mesa','Recreacion infantil',80,'unidades','Unidad',1,80,'entregado',NULL,'Valentina Rios','coordinador','2026-07-06 16:00-04'::timestamptz)
) AS v(categoria_id, centro_idx, nombre, descripcion, cantidad, unidad, presentacion, por_pres, cant_pres, estatus, vencimiento, insp_nombre, insp_rol, insp_at)
JOIN (SELECT id AS centro_id, row_number() OVER (ORDER BY id) rn FROM centros_acopio) c ON c.rn = v.centro_idx;
COMMIT;

-- ----------------------------------------------------------------------------
-- 12) AGENDA (~20) — turnos voluntario/camionero jul-ago 2026; estados variados
-- ----------------------------------------------------------------------------
BEGIN;
-- Turnos de voluntarios (11) — especialidad tomada del propio voluntario (coherente)
INSERT INTO agenda (tipo, voluntario_id, centro_id, inicio, fin, estado, nota, especialidad, turno, persona_nombre)
SELECT 'voluntario', vol.vol_id, c.centro_id, v.inicio, v.fin, v.estado, v.nota, vol.especialidad, v.turno, vol.nombre
FROM (VALUES
  (1,'2026-07-25 08:00-04'::timestamptz,'2026-07-25 16:00-04'::timestamptz,'confirmado','Turno de manana','manana'),
  (2,'2026-07-25 14:00-04'::timestamptz,'2026-07-26 02:00-04'::timestamptz,'confirmado','Guardia de enfermeria','tarde'),
  (3,'2026-07-26 08:00-04'::timestamptz,'2026-07-26 16:00-04'::timestamptz,'ocupado','Logistica de acopio','manana'),
  (4,'2026-07-27 18:00-04'::timestamptz,'2026-07-27 23:00-04'::timestamptz,'disponible','Cobertura de prensa','noche'),
  (7,'2026-07-28 08:00-04'::timestamptz,'2026-07-28 16:00-04'::timestamptz,'confirmado','Consulta especializada','manana'),
  (9,'2026-07-29 08:00-04'::timestamptz,'2026-07-29 16:00-04'::timestamptz,'ocupado','Inventario general','manana'),
  (13,'2026-07-30 08:00-04'::timestamptz,'2026-07-30 20:00-04'::timestamptz,'confirmado','Jornada prenatal','manana'),
  (1,'2026-08-01 08:00-04'::timestamptz,'2026-08-01 16:00-04'::timestamptz,'cancelado','Reprogramado','manana'),
  (11,'2026-08-02 06:00-04'::timestamptz,'2026-08-03 06:00-04'::timestamptz,'confirmado','Turno 24h transporte','manana'),
  (2,'2026-08-04 14:00-04'::timestamptz,'2026-08-05 02:00-04'::timestamptz,'disponible','Guardia nocturna','tarde'),
  (8,'2026-08-05 08:00-04'::timestamptz,'2026-08-05 20:00-04'::timestamptz,'ocupado','Coordinacion despacho','manana')
) AS v(vol_rn, inicio, fin, estado, nota, turno)
JOIN (SELECT id AS vol_id, nombre, especialidad, row_number() OVER (ORDER BY nombre) rn FROM voluntarios WHERE email LIKE '%@avihelp.test') vol ON vol.rn = v.vol_rn
JOIN (SELECT id AS centro_id, row_number() OVER (ORDER BY id) rn FROM centros_acopio) c ON c.rn = ((v.vol_rn - 1) % 12) + 1;

-- Turnos de camioneros (9)
INSERT INTO agenda (tipo, camionero_id, centro_id, inicio, fin, estado, nota, turno, persona_nombre)
SELECT 'camionero', cam.cam_id, c.centro_id, v.inicio, v.fin, v.estado, v.nota, v.turno, cam.nombre
FROM (VALUES
  (1,'2026-07-25 06:00-04'::timestamptz,'2026-07-25 14:00-04'::timestamptz,'confirmado','Ruta costa este','manana'),
  (2,'2026-07-26 06:00-04'::timestamptz,'2026-07-26 14:00-04'::timestamptz,'confirmado','Reparto hospitales','manana'),
  (3,'2026-07-27 12:00-04'::timestamptz,'2026-07-27 20:00-04'::timestamptz,'ocupado','Recoleccion de donaciones','tarde'),
  (4,'2026-07-28 06:00-04'::timestamptz,'2026-07-28 14:00-04'::timestamptz,'disponible','Ruta Catia La Mar','manana'),
  (6,'2026-07-29 06:00-04'::timestamptz,'2026-07-29 18:00-04'::timestamptz,'confirmado','Carga refrigerada','manana'),
  (1,'2026-08-01 06:00-04'::timestamptz,'2026-08-01 14:00-04'::timestamptz,'cancelado','Camion en taller','manana'),
  (2,'2026-08-02 06:00-04'::timestamptz,'2026-08-02 14:00-04'::timestamptz,'confirmado','Reparto programado','manana'),
  (3,'2026-08-03 12:00-04'::timestamptz,'2026-08-03 20:00-04'::timestamptz,'ocupado','Traslado a refugios','tarde'),
  (4,'2026-08-04 06:00-04'::timestamptz,'2026-08-04 14:00-04'::timestamptz,'disponible','Ruta abierta','manana')
) AS v(cam_rn, inicio, fin, estado, nota, turno)
JOIN (SELECT id AS cam_id, nombre, row_number() OVER (ORDER BY created_at, id) rn FROM camioneros) cam ON cam.rn = v.cam_rn
JOIN (SELECT id AS centro_id, row_number() OVER (ORDER BY id) rn FROM centros_acopio) c ON c.rn = ((v.cam_rn - 1) % 12) + 1;
COMMIT;

-- ----------------------------------------------------------------------------
-- 13) ASIGNACIONES (~25) — voluntarios ACTIVOS (aprobados); org_id=centro;
--     estados tentativo/asignado; jul-ago 2026; con notas
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO asignaciones (voluntario_id, fecha, estado, org_id, notas)
SELECT vol.vol_id, v.fecha, v.estado, c.centro_id, v.notas
FROM (VALUES
  (1,'2026-07-25'::date,'asignado','Apoyo en jornada medica'),
  (2,'2026-07-25'::date,'asignado','Enfermeria en acopio'),
  (3,'2026-07-26'::date,'tentativo','Logistica pendiente de confirmar'),
  (4,'2026-07-26'::date,'asignado','Cobertura comunicacional'),
  (5,'2026-07-27'::date,'asignado','Chofer de apoyo'),
  (6,'2026-07-27'::date,'tentativo','Coordinacion de ruta'),
  (7,'2026-07-28'::date,'asignado','Consulta pediatrica'),
  (8,'2026-07-28'::date,'asignado','Despacho de insumos'),
  (1,'2026-07-29'::date,'tentativo','Segunda jornada tentativa'),
  (2,'2026-07-30'::date,'asignado','Guardia programada'),
  (3,'2026-07-31'::date,'asignado','Inventario mensual'),
  (4,'2026-08-01'::date,'tentativo','Evento de prensa'),
  (5,'2026-08-01'::date,'asignado','Traslado de donaciones'),
  (6,'2026-08-02'::date,'asignado','Recepcion de camiones'),
  (7,'2026-08-02'::date,'tentativo','Consulta a confirmar'),
  (8,'2026-08-03'::date,'asignado','Coordinacion de almacen'),
  (1,'2026-08-04'::date,'asignado','Jornada de vacunacion'),
  (2,'2026-08-04'::date,'tentativo','Refuerzo tentativo'),
  (3,'2026-08-05'::date,'asignado','Picking y despacho'),
  (4,'2026-08-05'::date,'asignado','Redes y difusion'),
  (5,'2026-08-06'::date,'tentativo','Ruta por confirmar'),
  (6,'2026-08-06'::date,'asignado','Logistica de entrega'),
  (7,'2026-08-07'::date,'asignado','Atencion en refugio'),
  (8,'2026-08-07'::date,'tentativo','Inventario tentativo'),
  (1,'2026-08-08'::date,'asignado','Cierre de jornada')
) AS v(vol_rn, fecha, estado, notas)
JOIN (SELECT id AS vol_id, row_number() OVER (ORDER BY created_at, id) rn FROM voluntarios WHERE estado='activo') vol ON vol.rn = ((v.vol_rn - 1) % 8) + 1
JOIN (SELECT id AS centro_id, row_number() OVER (ORDER BY id) rn FROM centros_acopio) c ON c.rn = ((v.vol_rn - 1) % 12) + 1;
COMMIT;

-- ----------------------------------------------------------------------------
-- 14) ENTREGAS (10) — codigo unico; estados variados; refs a insumo/hospital/
--     refugio/donacion/receptor/camion/camionero/oferta
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO entregas
  (codigo, insumo_id, hospital_id, refugio_id, donacion_id, receptor_id, camion_id, camionero_id,
   oferta_id, area, cantidad, estado, entrega_nombre, entrega_telefono,
   recibido_por_nombre, recibido_at, lugar, nota)
SELECT v.codigo, i.insumo_id, v.hospital_id, v.refugio_id, don.donacion_id, rec.receptor_id,
       cami.camion_id, camr.camionero_id, ofe.oferta_id, v.area, v.cantidad, v.estado,
       v.entrega_nombre, v.entrega_telefono, v.recibido_por, v.recibido_at, v.lugar, v.nota
FROM (VALUES
  (1,'ENT-2026-0001','85e852a8-1803-4cd2-b708-b1db34ec0f51'::uuid,NULL::uuid,1,1,1,1,1,'Emergencia',100,'recibido','Wilmer Aguilar','0414-2000001','Dra. Guardia JM','2026-07-15 11:00-04'::timestamptz,'Hospital JM de los Rios','Entrega completa verificada'),
  (2,'ENT-2026-0002','682ee4c2-202d-4b25-81e1-384ce4e8274f'::uuid,NULL::uuid,2,2,2,2,2,'Quirofano',50,'en_camino_hospital','Ramon Belisario','0412-2000002',NULL,NULL,'Hospital Domingo Luciani','En transito al hospital'),
  (3,'ENT-2026-0003',NULL::uuid,'def172fd-f9c9-430d-b20e-f49b71f23603'::uuid,3,3,3,3,3,'Farmacia',40,'en_camino_acopio','Douglas Camacho','0416-2000003',NULL,NULL,'Centro de Acopio La Guaira','Recogiendo en donante'),
  (4,'ENT-2026-0004','787e20e3-a486-4fe9-8a1b-285526612bfc'::uuid,NULL::uuid,4,4,4,4,4,'Neonatal',500,'recibido','Nelson Duran','0424-2000004','Coord. Neonatal','2026-07-16 09:30-04'::timestamptz,'Maternidad Concepcion Palacios','Recibido conforme'),
  (5,'ENT-2026-0005',NULL::uuid,'ad5b7f9c-3a45-421a-9b7d-37934c2b8118'::uuid,5,5,6,6,5,'General',280,'en_acopio','Yorman Figueroa','0412-2000006',NULL,NULL,'Universidad Maritima del Caribe','Almacenado en acopio'),
  (6,'ENT-2026-0006','d918426b-bcbd-4bc8-868e-f466d034481d'::uuid,NULL::uuid,6,6,1,1,6,'Traumatologia',30,'registrada','Wilmer Aguilar','0414-2000001',NULL,NULL,'Hospital Perez Carreno','Pendiente de despacho'),
  (7,'ENT-2026-0007',NULL::uuid,'6b00a8da-052c-4d8b-bff8-a5ab16f5be59'::uuid,7,1,2,2,7,'Neonatal',80,'rechazado','Ramon Belisario','0412-2000002','Responsable Refugio','2026-07-17 14:00-04'::timestamptz,'Refugio para abuelos','Rechazado: proximo a vencer'),
  (8,'ENT-2026-0008','eb83b377-312c-48cb-aa57-5e4fe2ca1200'::uuid,NULL::uuid,9,2,3,3,8,'Neumologia',150,'en_camino_hospital','Douglas Camacho','0416-2000003',NULL,NULL,'Hospital Militar Carlos Arvelo','En ruta'),
  (9,'ENT-2026-0009',NULL::uuid,'1a530d89-4e0d-4404-b908-a42ea36498e2'::uuid,11,3,4,4,NULL::int,'Higiene',150,'recibido','Nelson Duran','0424-2000004','Director UENB','2026-07-18 10:00-04'::timestamptz,'UENB 10 de Marzo','Entrega a refugio'),
  (10,'ENT-2026-0010','48593e81-1e66-43ff-957e-cd2628c65075'::uuid,NULL::uuid,14,4,6,6,NULL::int,'Laboratorio',200,'cancelado','Yorman Figueroa','0412-2000006',NULL,NULL,'Hospital Jose Maria Vargas','Cancelada por duplicidad')
) AS v(insumo_rn, codigo, hospital_id, refugio_id, donacion_rn, receptor_rn, camion_rn, camionero_rn, oferta_rn, area, cantidad, estado, entrega_nombre, entrega_telefono, recibido_por, recibido_at, lugar, nota)
JOIN (SELECT id AS insumo_id, row_number() OVER (ORDER BY id) rn FROM insumos) i ON i.rn = v.insumo_rn
JOIN (SELECT id AS donacion_id, row_number() OVER (ORDER BY id) rn FROM donaciones) don ON don.rn = v.donacion_rn
JOIN (SELECT id AS receptor_id, row_number() OVER (ORDER BY id) rn FROM receptores) rec ON rec.rn = v.receptor_rn
JOIN (SELECT id AS camion_id, row_number() OVER (ORDER BY id) rn FROM camiones) cami ON cami.rn = v.camion_rn
JOIN (SELECT id AS camionero_id, row_number() OVER (ORDER BY id) rn FROM camioneros) camr ON camr.rn = v.camionero_rn
LEFT JOIN (SELECT id AS oferta_id, row_number() OVER (ORDER BY id) rn FROM ofertas) ofe ON ofe.rn = v.oferta_rn;
COMMIT;

-- ----------------------------------------------------------------------------
-- 15) MATCH_SUGERENCIAS (6) — oferta + hospital + insumo; estatus variados
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO match_sugerencias
  (oferta_id, hospital_id, insumo_id, cantidad_sugerida, razon, estatus, aprobado_por)
SELECT ofe.oferta_id, v.hospital_id, i.insumo_id, v.cantidad_sugerida, v.razon, v.estatus, v.aprobado_por
FROM (VALUES
  (1,'85e852a8-1803-4cd2-b708-b1db34ec0f51'::uuid,4,300,'Coincide guantes esteriles con necesidad de emergencia','aprobado','82f8417b-d042-4959-98ba-b011415de254'::uuid),
  (2,'85e852a8-1803-4cd2-b708-b1db34ec0f51'::uuid,5,150,'Suero fisiologico disponible para emergencia pediatrica','sugerido',NULL::uuid),
  (3,'27fe6f72-76e0-49e2-b4fa-04f682980c69'::uuid,25,80,'Antibioticos proximos a vencer cubren solicitud','sugerido',NULL::uuid),
  (5,'787e20e3-a486-4fe9-8a1b-285526612bfc'::uuid,17,400,'Panales infantiles para area neonatal','aprobado','5233416a-316c-4796-aa16-dfe7f950de31'::uuid),
  (6,'c30617f8-410e-422f-b507-2c08b8592695'::uuid,41,10,'Nebulizadores disponibles para neumologia','rechazado','82f8417b-d042-4959-98ba-b011415de254'::uuid),
  (7,'787e20e3-a486-4fe9-8a1b-285526612bfc'::uuid,18,100,'Formula lactea para neonatologia','sugerido',NULL::uuid)
) AS v(oferta_rn, hospital_id, insumo_rn, cantidad_sugerida, razon, estatus, aprobado_por)
JOIN (SELECT id AS oferta_id, row_number() OVER (ORDER BY id) rn FROM ofertas) ofe ON ofe.rn = v.oferta_rn
JOIN (SELECT id AS insumo_id, row_number() OVER (ORDER BY id) rn FROM insumos) i ON i.rn = v.insumo_rn;
COMMIT;

-- ----------------------------------------------------------------------------
-- 16) NOTIFICACIONES (8) — usuario_destino_id (profile real); insumo/donacion opc.
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO notificaciones (usuario_destino_id, necesidad_id, donacion_id, mensaje, leida)
SELECT v.usuario_destino_id, i.insumo_id, don.donacion_id, v.mensaje, v.leida
FROM (VALUES
  ('82f8417b-d042-4959-98ba-b011415de254'::uuid,1,1,'Nueva donacion recibida para Paracetamol pediatrico',false),
  ('752d347e-f0d8-4a4c-a9ad-ac937f3a2e72'::uuid,2,2,'Donacion en camino para Amoxicilina suspension',false),
  ('5233416a-316c-4796-aa16-dfe7f950de31'::uuid,4,4,'Entrega completada de guantes esteriles',true),
  ('ed882a22-f7b6-4ab4-9986-a791b5a56c54'::uuid,9,NULL::int,'Tu oferta fue vinculada a una solicitud abierta',false),
  ('82f8417b-d042-4959-98ba-b011415de254'::uuid,8,8,'Una donacion fue cancelada por el donante',true),
  ('563bcc3c-cab8-4a16-96cc-848f2fa504ec'::uuid,NULL::int,11,'Donacion de Alcaldia de Vargas recibida en acopio',false),
  ('752d347e-f0d8-4a4c-a9ad-ac937f3a2e72'::uuid,12,12,'Insulina NPH en camino, verificar cadena de frio',false),
  ('1dddbcd3-3c64-4081-bb65-2109684f6a06'::uuid,NULL::int,NULL::int,'Fuiste asignado a una jornada el 25 de julio',false)
) AS v(usuario_destino_id, insumo_rn, donacion_rn, mensaje, leida)
LEFT JOIN (SELECT id AS insumo_id, row_number() OVER (ORDER BY id) rn FROM insumos) i ON i.rn = v.insumo_rn
LEFT JOIN (SELECT id AS donacion_id, row_number() OVER (ORDER BY id) rn FROM donaciones) don ON don.rn = v.donacion_rn;
COMMIT;
