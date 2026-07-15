-- 1. EMPRESA
CREATE TABLE Empresa (
    id_empresa INT NOT NULL,
    nombre VARCHAR(150),
    numero VARCHAR(50),
    CONSTRAINT PK_Empresa PRIMARY KEY (id_empresa)
);

-- 2. EMPLEADO
CREATE TABLE Empleado (
    rut_empleado VARCHAR(12) NOT NULL,
    nombre VARCHAR(100),
    APP VARCHAR(100), -- Apellido Paterno
    APM VARCHAR(100), -- Apellido Materno
    id_empresa INT,
    CONSTRAINT PK_Empleado PRIMARY KEY (rut_empleado),
    CONSTRAINT FK_Empleado_Empresa FOREIGN KEY (id_empresa) 
        REFERENCES Empresa (id_empresa) ON UPDATE CASCADE ON DELETE SET NULL
);

-- 3. COMUNIDAD
CREATE TABLE Comunidad (
    id_comunidad INT NOT NULL,
    nombre VARCHAR(150),
    rut_empleado_administrador VARCHAR(12),
    calle VARCHAR(150),
    numero VARCHAR(50),
    id_empresa INT,
    fecha_inicio_gestion VARCHAR(10),
    CONSTRAINT PK_Comunidad PRIMARY KEY (id_comunidad),
    CONSTRAINT FK_Comunidad_Empleado_Admin FOREIGN KEY (rut_empleado_administrador) 
        REFERENCES Empleado (rut_empleado) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT FK_Comunidad_Empresa FOREIGN KEY (id_empresa) 
        REFERENCES Empresa (id_empresa) ON UPDATE CASCADE ON DELETE SET NULL
);

-- 4. AREA COMUN
CREATE TABLE Area_Comun (
    id_area INT NOT NULL,
    nombre VARCHAR(150),
    metros REAL,
    tipo VARCHAR(100),
    id_comunidad INT,
    CONSTRAINT PK_Area_Comun PRIMARY KEY (id_area),
    CONSTRAINT FK_Area_Comun_Comunidad FOREIGN KEY (id_comunidad) 
        REFERENCES Comunidad (id_comunidad) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 5. MANTENCION
CREATE TABLE Mantencion (
    id_mantencion INT NOT NULL,
    costo REAL,
    descripcion TEXT,
    fecha_ejecucion VARCHAR(10),
    id_area INT,
    CONSTRAINT PK_Mantencion PRIMARY KEY (id_mantencion),
    CONSTRAINT FK_Mantencion_Area FOREIGN KEY (id_area) 
        REFERENCES Area_Comun (id_area) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 6. DEPARTAMENTO
CREATE TABLE Departamento (
    id_departamento INT NOT NULL,
    numero_unidad VARCHAR(50),
    metros REAL,
    prorrateo REAL,
    habitado VARCHAR(50), -- Ej: 'dueño', 'arrendatario'
    id_comunidad INT,
    CONSTRAINT PK_Departamento PRIMARY KEY (id_departamento),
    CONSTRAINT FK_Departamento_Comunidad FOREIGN KEY (id_comunidad) 
        REFERENCES Comunidad (id_comunidad) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 7. PERSONA (Residentes y Comité)
CREATE TABLE Persona (
    rut VARCHAR(12) NOT NULL,
    nombre VARCHAR(100),
    APP VARCHAR(100), -- Apellido Paterno
    id_depto_base INT, -- Departamento donde vive principalmente
    APM VARCHAR(100), -- Apellido Materno
    sexo VARCHAR(20),
    salario INT,
    fecha_nacimiento VARCHAR(10),
    calle VARCHAR(150),
    numero_calle VARCHAR(50),
    cp VARCHAR(20),
    es_residente INT, -- Booleano (1 o 0)
    es_comite INT,    -- Booleano (1 o 0)
    rut_supervisor VARCHAR(12), -- Auto-relación para el comité
    CONSTRAINT PK_Persona PRIMARY KEY (rut),
    CONSTRAINT FK_Persona_Depto FOREIGN KEY (id_depto_base) 
        REFERENCES Departamento (id_departamento) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT FK_Persona_Supervisor FOREIGN KEY (rut_supervisor) 
        REFERENCES Persona (rut) ON UPDATE CASCADE ON DELETE SET NULL
);

-- 8. PROPIEDAD DEPARTAMENTO (Relación N:M entre Dueños y Deptos)
CREATE TABLE Propiedad_Departamento (
    id_departamento INT NOT NULL,
    rut_dueno VARCHAR(12) NOT NULL,
    CONSTRAINT PK_Propiedad_Departamento PRIMARY KEY (id_departamento, rut_dueno),
    CONSTRAINT FK_Prop_Depto_Depto FOREIGN KEY (id_departamento) 
        REFERENCES Departamento (id_departamento) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_Prop_Depto_Persona FOREIGN KEY (rut_dueno) 
        REFERENCES Persona (rut) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 9. ESTACIONAMIENTO
CREATE TABLE Estacionamiento (
    id_estacionamiento INT NOT NULL,
    numero_estacionamiento VARCHAR(50),
    tipo VARCHAR(100),
    id_comunidad INT,
    CONSTRAINT PK_Estacionamiento PRIMARY KEY (id_estacionamiento),
    CONSTRAINT FK_Estacionamiento_Comunidad FOREIGN KEY (id_comunidad) 
        REFERENCES Comunidad (id_comunidad) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 10. PROPIEDAD ESTACIONAMIENTO (Relación N:M entre Dueños y Estacionamientos)
CREATE TABLE Propiedad_Estacionamiento (
    rut_dueno VARCHAR(12) NOT NULL,
    id_estacionamiento INT NOT NULL,
    CONSTRAINT PK_Propiedad_Estacionamiento PRIMARY KEY (rut_dueno, id_estacionamiento),
    CONSTRAINT FK_Prop_Est_Persona FOREIGN KEY (rut_dueno) 
        REFERENCES Persona (rut) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_Prop_Est_Estac FOREIGN KEY (id_estacionamiento) 
        REFERENCES Estacionamiento (id_estacionamiento) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 11. HISTORIAL USO AREA (Reserva / Uso de áreas comunes por residentes)
CREATE TABLE Historial_Uso_Area (
    rut_residente VARCHAR(12) NOT NULL,
    id_area INT NOT NULL,
    fecha_registro VARCHAR(10) NOT NULL,
    horas_semana REAL,
    CONSTRAINT PK_Historial_Uso_Area PRIMARY KEY (rut_residente, id_area, fecha_registro),
    CONSTRAINT FK_Historial_Persona FOREIGN KEY (rut_residente) 
        REFERENCES Persona (rut) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_Historial_Area FOREIGN KEY (id_area) 
        REFERENCES Area_Comun (id_area) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 12. FAMILIAR (De las personas/residentes)
CREATE TABLE Familiar (
    id_familiar INT NOT NULL,
    rut_residente_principal VARCHAR(12),
    nombre VARCHAR(100),
    APP VARCHAR(100),
    APM VARCHAR(100),
    sexo VARCHAR(20),
    fecha_nacimiento VARCHAR(10),
    parentesco VARCHAR(100),
    CONSTRAINT PK_Familiar PRIMARY KEY (id_familiar),
    CONSTRAINT FK_Familiar_Residente FOREIGN KEY (rut_residente_principal) 
        REFERENCES Persona (rut) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 13. GASTO COMUN (Gasto general mensual de la comunidad)
CREATE TABLE Gasto_Comun (
    id_gasto_general INT NOT NULL,
    mes VARCHAR(20),
    año INT,
    monto_total_acumulado INT,
    id_comunidad INT,
    CONSTRAINT PK_Gasto_Comun PRIMARY KEY (id_gasto_general),
    CONSTRAINT FK_GastoComun_Comunidad FOREIGN KEY (id_comunidad) 
        REFERENCES Comunidad (id_comunidad) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 14. COBRO GASTO COMUN (Cobro individualizado por departamento)
CREATE TABLE Cobro_Gasto_Comun (
    id_cobro INT NOT NULL,
    id_departamento INT,
    valor_calculado INT,
    fecha_vencimiento VARCHAR(10),
    id_gasto_general INT,
    estado_pago VARCHAR(50), -- Ej: 'Pendiente', 'Pagado', 'Atrasado'
    CONSTRAINT PK_Cobro_Gasto_Comun PRIMARY KEY (id_cobro),
    CONSTRAINT FK_Cobro_Depto FOREIGN KEY (id_departamento) 
        REFERENCES Departamento (id_departamento) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_Cobro_GastoGeneral FOREIGN KEY (id_gasto_general) 
        REFERENCES Gasto_Comun (id_gasto_general) ON UPDATE CASCADE ON DELETE CASCADE
);