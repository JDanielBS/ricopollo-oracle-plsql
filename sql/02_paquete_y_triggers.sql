-- Encabezado del paquete
CREATE OR REPLACE PACKAGE PkgChicken24 AS

    -- Procedimiento para la limpieza de datos
    PROCEDURE CleanFile24;
    -- Procedimiento para sacar las transacciones con codigo repetido y diferente nombre
    PROCEDURE EXTRAER_HISTORICO_NOMBRES;
    -- Procedimiento para sacar las transacciones con codigo repetido y diferente precio
    PROCEDURE EXTRAER_HISTORICO_PRECIOS;
    -- Procedimiento para extraer los productos
    PROCEDURE EXTRAER_PRODUCTOS;
    -- Procedimiento para guardar los productos con inconsistencias
    PROCEDURE EVIDENCIEI;
    -- Procedimiento para mantenerla tabla mermas
    PROCEDURE PRODUCTOS_MERMAS;
    -- Funcion y procedimiento para retornar la información de un producto según su numero
    FUNCTION INFORME_PRODUCTO RETURN CLOB;
    -- Procedimiento para mantener los 8 peores productos
    PROCEDURE GET_PEORES_PRODUCTOS;
    -- Procedimiento para enviar un correo
    PROCEDURE enviar_correo (
        p_desde       IN VARCHAR2,
        p_para        IN VARCHAR2,
        p_asunto      IN VARCHAR2,
        p_mensaje     IN VARCHAR2,
        p_smtp_host   IN VARCHAR2,
        p_smtp_puerto IN NUMBER,
        p_usuario     IN VARCHAR2,
        p_contrasena  IN VARCHAR2
    );
    
    -- Variables
    CONSECUTIVO_PRODUCTO NUMBER;
    ACLAVE_PRODUCTO NUMBER;
    
END PkgChicken24;
/

----------------------------------------------------------------      

-- Cuerpo del paquete
CREATE OR REPLACE PACKAGE BODY PkgChicken24 AS

    -- Procedimiento para la limpieza de datos (tener en cuenta cambiar los '?' por el caracter en el informe en el informe)
    PROCEDURE CleanFile24 AS
    BEGIN
        -- Corrige las palabras parecidas a  almacen, dañó y tamaño
        UPDATE TRANSACCIONES
        SET obs01 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs01), 'AL?ACEN', 'ALMACEN'), 'DA?', 'DAÑO'), 'TAMA?O', 'TAMAÑO'), 'TAMA?', 'TAMAÑO')
        WHERE obs01 LIKE '%AL?ACEN%' OR obs01 LIKE '%DA?%' OR obs01 LIKE '%TAMA?O%' OR obs01 LIKE '%TAMA?%';
        
        -- Corrige las palabras parecidas a pequeño
        UPDATE TRANSACCIONES
        SET obs01 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs01), 'PEQUE?O', 'PEQUEÑO'), 'PEUE?O', 'PEQUEÑO'), 'PEQE?', 'PEQUEÑO'), 'PEQUE?', 'PEQUEÑO')
        WHERE obs01 LIKE '%PEQUE?O%' OR obs01 LIKE '%PEUE?O%' OR obs01 LIKE '%PEQE?%' OR obs01 LIKE '%PEQUE?%';
        
        -- Corrige las palabras parecidas a pequeños, pequeñas, habló con y llegó el
        UPDATE TRANSACCIONES
        SET obs01 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs01), 'PEQUE?S', 'PEQUEÑOS'), 'PEQUE?AS', 'PEQUEÑAS'), 'LLEG?L', 'LLEGÓ EL'), 'HABL?ON', 'HABLÓ CON')
        WHERE obs01 LIKE '%PEQUE?S%' OR obs01 LIKE '%PEQUE?AS%' OR obs01 LIKE '%LLEG?L%' OR obs01 LIKE '%HABL?ON%';
        
        -- Corrige las palabras parecidas a salida y señora
        UPDATE TRANSACCIONES
        SET obs01 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs01), 'SA?LIODA', 'SALIDA'), 'SAL?IDA', 'SALIDA'), 'SE?ORA', 'SEÑORA'), 'SE?RA', 'SEÑORA')
        WHERE obs01 LIKE '%SA?LIODA%' OR obs01 LIKE '%SAL?IDA%' OR obs01 LIKE '%SE?ORA%' OR obs01 LIKE '%SE?RA%';
        
        -- Corrige las palabras parecidas a señor, para, norte y mañana
        UPDATE TRANSACCIONES
        SET obs01 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs01), 'SE?R', 'SEÑOR'), 'P?RA', 'PARA'), 'NOT?RTE', 'NORTE'), 'MA?NA', 'MAÑANA')
        WHERE obs01 LIKE '%SE?R%' OR obs01 LIKE '%P?RA%' OR obs01 LIKE '%NOT?RTE%' OR obs01 LIKE '%MA?NA%';
        
        -- Corrige las palabras parecidas a producto
        UPDATE TRANSACCIONES
        SET obs01 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs01), 'P?DUCTO', 'PRODUCTO'), '?ODUCTO', 'PRODUCTO'), 'P?RODUCTO', 'PRODUCTO'), '?PRODUCTO', 'PRODUCTO')
        WHERE obs01 LIKE '%P?DUCTO%' OR obs01 LIKE '%?ODUCTO%' OR obs01 LIKE '%P?RODUCTO%' OR obs01 LIKE '%?PRODUCTO%';
        
        /* Corrige las palabras maño (de tamaño), ño (de tamaño y pequeño), ñas (de pequeñas), ñana (de mañana), la y más (estas si están solas),
        estas palabras probablemente estan en obs02 ya que completan algunas en obs01*/
        UPDATE TRANSACCIONES
        SET obs01 = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs01), 'MA?', 'MAÑO'), '?O', 'ÑO'), '?AS', 'ÑAS'), '?ANA', 'ÑANA'), 'L?', 'LA'), 'M?S', 'MÁS')
        WHERE obs01 LIKE '%MA?%' OR obs01 LIKE '%?O%' OR obs01 LIKE '%?AS%' OR obs01 LIKE '%?ANA%' OR obs01 LIKE '%L?%' OR obs01 LIKE '%M?S%';
        
        ------------------------------------
        
        -- Ahora realizamos el mismo procedimiento pero con la columna obs02
        UPDATE TRANSACCIONES
        SET obs02 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs02), 'AL?ACEN', 'ALMACEN'), 'DA?', 'DAÑO'), 'TAMA?O', 'TAMAÑO'), 'TAMA?', 'TAMAÑO')
        WHERE obs02 LIKE '%AL?ACEN%' OR obs02 LIKE '%DA?%' OR obs02 LIKE '%TAMA?O%' OR obs02 LIKE '%TAMA?%';

        UPDATE TRANSACCIONES
        SET obs02 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs02), 'PEQUE?O', 'PEQUEÑO'), 'PEUE?O', 'PEQUEÑO'), 'PEQE?', 'PEQUEÑO'), 'PEQUE?', 'PEQUEÑO')
        WHERE obs02 LIKE '%PEQUE?O%' OR obs02 LIKE '%PEUE?O%' OR obs02 LIKE '%PEQE?%' OR obs02 LIKE '%PEQUE?%';
        
        UPDATE TRANSACCIONES
        SET obs02 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs02), 'PEQUE?S', 'PEQUEÑOS'), 'PEQUE?AS', 'PEQUEÑAS'), 'LLEG?L', 'LLEGÓ EL'), 'HABL?ON', 'HABLÓ CON')
        WHERE obs02 LIKE '%PEQUE?S%' OR obs02 LIKE '%PEQUE?AS%' OR obs02 LIKE '%LLEG?L%' OR obs02 LIKE '%HABL?ON%';
        
        UPDATE TRANSACCIONES
        SET obs02 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs02), 'SA?LIODA', 'SALIDA'), 'SAL?IDA', 'SALIDA'), 'SE?ORA', 'SEÑORA'), 'SE?RA', 'SEÑORA')
        WHERE obs02 LIKE '%SA?LIODA%' OR obs02 LIKE '%SAL?IDA%' OR obs02 LIKE '%SE?ORA%' OR obs02 LIKE '%SE?RA%';
        
        UPDATE TRANSACCIONES
        SET obs02 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs02), 'SE?R', 'SEÑOR'), 'P?RA', 'PARA'), 'NOT?RTE', 'NORTE'), 'MA?NA', 'MAÑANA')
        WHERE obs02 LIKE '%SE?R%' OR obs02 LIKE '%P?RA%' OR obs02 LIKE '%NOT?RTE%' OR obs02 LIKE '%MA?NA%';
        
        UPDATE TRANSACCIONES
        SET obs02 = REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs02), 'P?DUCTO', 'PRODUCTO'), '?ODUCTO', 'PRODUCTO'), 'P?RODUCTO', 'PRODUCTO'), '?PRODUCTO', 'PRODUCTO')
        WHERE obs02 LIKE '%P?DUCTO%' OR obs02 LIKE '%?ODUCTO%' OR obs02 LIKE '%P?RODUCTO%' OR obs02 LIKE '%?PRODUCTO%';
        
        UPDATE TRANSACCIONES
        SET obs02 = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(UPPER(obs02), 'MA?', 'MAÑO'), '?O', 'ÑO'), '?AS', 'ÑAS'), '?ANA', 'ÑANA'), 'L?', 'LA'), 'M?S', 'MÁS')
        WHERE obs02 LIKE '%MA?%' OR obs02 LIKE '%?O%' OR obs02 LIKE '%?AS%' OR obs02 LIKE '%?ANA%' OR obs02 LIKE '%L?%' OR obs02 LIKE '%M?S%';
        
    END CleanFile24;

    -- Procedimiento para sacar las transacciones con codigo repetido y diferente nombre
    PROCEDURE EXTRAER_HISTORICO_NOMBRES AS
    BEGIN
    -- Recorremos todos aquellos codigos que aparecen más de una vez despues de haberlos agrupado
        FOR I IN (SELECT CODPRO FROM (SELECT CODPRO, NOMPRO FROM TRANSACCIONES GROUP BY CODPRO, NOMPRO) 
                  GROUP BY CODPRO HAVING COUNT(CODPRO) > 1 ORDER BY CODPRO) LOOP
            -- Filtramos por los codigos y los volvemos a agrupar para ahora obtener el nombre tambien
            FOR J IN (SELECT CODPRO, NOMPRO FROM TRANSACCIONES WHERE CODPRO = I.CODPRO GROUP BY CODPRO, NOMPRO) LOOP
                INSERT INTO HISTORICO_NOMPRO VALUES (J.CODPRO, J.NOMPRO);
            END LOOP;
        END LOOP; 
    END EXTRAER_HISTORICO_NOMBRES;
    
    -- Procedimiento para sacar las transacciones con codigo repetido y diferente precio
    PROCEDURE EXTRAER_HISTORICO_PRECIOS AS
    BEGIN
    -- Recorremos todos aquellos codigos que aparecen más de una vez despues de haberlos agrupado
        FOR I IN (SELECT CODPRO FROM (SELECT CODPRO, PRECIO FROM TRANSACCIONES GROUP BY CODPRO, PRECIO) 
                  GROUP BY CODPRO HAVING COUNT(CODPRO) > 1 ORDER BY CODPRO) LOOP
            -- Filtramos por los codigos y los volvemos a agrupar para ahora obtener el precio tambien
            FOR J IN (SELECT CODPRO, PRECIO FROM TRANSACCIONES WHERE CODPRO = I.CODPRO GROUP BY CODPRO, PRECIO) LOOP
                INSERT INTO HISTORICO_PRECIOS VALUES (J.CODPRO, J.PRECIO);
            END LOOP;
        END LOOP; 
    END EXTRAER_HISTORICO_PRECIOS;

    -- Procedimiento para extraer los productos a la tabla PRODBD2
    PROCEDURE EXTRAER_PRODUCTOS AS
        CURSOR MIC IS
            SELECT CODPRO, MAX(NOMPRO) NOMPRO, MAX(PRECIO) PRECIO FROM TRANSACCIONES
            GROUP BY CODPRO
            ORDER BY CODPRO;
    BEGIN
        FOR REC IN MIC LOOP
            INSERT INTO PRODBD2(CODPRO, NOMPRO, PRECIO) VALUES (REC.CODPRO, REC.NOMPRO, REC.PRECIO);
        END LOOP;
    END EXTRAER_PRODUCTOS;
    
    -- Procedimiento para sacar las insconsistencias en productos de transacciones
    PROCEDURE EVIDENCIEI AS
        CURSOR MIC IS SELECT CODPRO, NOMPRO FROM TRANSACCIONES WHERE NOMPRO IN (
            SELECT NOMPRO FROM (
                SELECT NOMPRO, CODPRO FROM TRANSACCIONES GROUP BY NOMPRO, CODPRO ORDER BY NOMPRO
            ) GROUP BY NOMPRO HAVING COUNT(*) > 1
        ) GROUP BY CODPRO, NOMPRO ORDER BY CODPRO;
        BEGIN
            FOR REC IN MIC LOOP
                INSERT INTO INCONSISTENCIAS VALUES (REC.CODPRO, REC.NOMPRO);
            END LOOP;
    END EVIDENCIEI;
    
    -- Procedimiento para extraer los productos con problemas de mermas
    PROCEDURE PRODUCTOS_MERMAS AS
    BEGIN
        DELETE FROM MERMAS2;
        FOR I IN (SELECT CODPRO, OBS01, OBS02, AU_FECHA
                  FROM TRANSACCIONES WHERE (OBS01 LIKE '%MERMA%' OR OBS02 LIKE '%MERMA%')
                  AND TO_CHAR(AU_FECHA, 'D') BETWEEN 2 AND 6) LOOP
            -- Si el registro no existe, se inserta en la tabla
                INSERT INTO MERMAS2 VALUES (I.CODPRO, I.AU_FECHA, I.OBS01, I.OBS02);
        END LOOP;
    END PRODUCTOS_MERMAS;
    
    -- Funcion para obtener un reporte de un producto
    FUNCTION INFORME_PRODUCTO RETURN CLOB AS 
        INFORME CLOB;
        CODP NUMBER;
        NOMP VARCHAR(40);
        STOCK NUMBER;
        ANO NUMBER;
        MES VARCHAR2(20);
        VENTAS NUMBER;
        GANANCIAS NUMBER;
        
    BEGIN
        CODP := '&Ingrese_el_codigo_del_producto_a_buscar';
        -- Obtenemos la cantidad de ventas, la suma de la cantidad de unidades vendidas por el precio y el stock
        SELECT NOMPRO INTO NOMP FROM PRODBD2 WHERE CODPRO = CODP;
        SELECT SUM(CANUNI), SUM(PRECIO*CANUNI) INTO VENTAS, GANANCIAS FROM TRANSACCIONES
        WHERE CODPRO = CODP GROUP BY CODPRO;
        -- Se estima que el stock es un 60% mayor a la cantidad de ventas
        STOCK := VENTAS * 1.6;
        
        INFORME := 'Código: ' || CODP || '; Producto: ' || NOMP || '; En stock: ' || STOCK || '; Número de ventas: ' || VENTAS || '; Total Valor de ventas: ' || GANANCIAS;
        
        -- Obtenemos el año y el mes con más ventas (el mes de un año que puede ser diferente del año con más ventas)
        SELECT YEA_R INTO ANO FROM (SELECT SUM(CANUNI) VENT, EXTRACT(YEAR FROM AU_FECHA) YEA_R FROM TRANSACCIONES 
                                    WHERE CODPRO = CODP GROUP BY EXTRACT(YEAR FROM AU_FECHA) ORDER BY VENT DESC)
        WHERE ROWNUM = 1;
        SELECT 'mes '|| M || ' del año ' ||YEA_R INTO MES 
        FROM (SELECT SUM(CANUNI) VENT, EXTRACT(YEAR FROM AU_FECHA) YEA_R, TO_CHAR(AU_FECHA, 'MM') M
              FROM TRANSACCIONES WHERE CODPRO = CODP GROUP BY EXTRACT(YEAR FROM AU_FECHA), TO_CHAR(AU_FECHA, 'MM') ORDER BY VENT DESC)
        WHERE ROWNUM = 1;
        INFORME := INFORME || '; Año mejores ventas: ' || ANO || '; Mes de mejores ventas: ' || MES;
        
        -- Obtenemos el año y el mes con menos ventas (el mes de un año que puede ser diferente del año con menos ventas)
        SELECT YEA_R INTO ANO FROM (SELECT SUM(CANUNI) VENT, EXTRACT(YEAR FROM AU_FECHA) YEA_R FROM TRANSACCIONES 
                                    WHERE CODPRO = CODP GROUP BY EXTRACT(YEAR FROM AU_FECHA) ORDER BY VENT ASC)
        WHERE ROWNUM = 1;
        SELECT 'mes '|| M || ' del año ' ||YEA_R INTO MES 
        FROM (SELECT SUM(CANUNI) VENT, EXTRACT(YEAR FROM AU_FECHA) YEA_R, TO_CHAR(AU_FECHA, 'MM') M
              FROM TRANSACCIONES WHERE CODPRO = CODP GROUP BY EXTRACT(YEAR FROM AU_FECHA), TO_CHAR(AU_FECHA, 'MM') ORDER BY VENT ASC)
        WHERE ROWNUM = 1;
        INFORME := INFORME || '; Año peores ventas: ' || ANO || '; Mes de peores ventas: ' || MES;
        
        
        RETURN INFORME;
    END INFORME_PRODUCTO;


    -- Procedimiento para extraer los 8 peores productos
    PROCEDURE GET_PEORES_PRODUCTOS AS
        CURSOR MIC IS SELECT * FROM (
                SELECT CODPRO, NOMPRO, SUM(CANUNI) TOTAL_VENTAS
                FROM TRANSACCIONES
                WHERE FECMOV <= (SELECT MAX(FECMOV) FROM TRANSACCIONES)
                AND FECMOV >= (SELECT ADD_MONTHS(MAX(FECMOV), -60) FROM TRANSACCIONES)
                GROUP BY CODPRO, NOMPRO
                ORDER BY TOTAL_VENTAS ASC
            ) WHERE ROWNUM <= 8;
        BEGIN
            DELETE FROM PEORES_PRODUCTOS;
            FOR REC IN MIC LOOP
                INSERT INTO PEORES_PRODUCTOS VALUES (REC.CODPRO, REC.TOTAL_VENTAS);
            END LOOP;
    END GET_PEORES_PRODUCTOS;
    
    -- Procedimiento para enviar un correo
    PROCEDURE enviar_correo (
        p_desde       IN VARCHAR2,
        p_para        IN VARCHAR2,
        p_asunto      IN VARCHAR2,
        p_mensaje     IN VARCHAR2,
        p_smtp_host   IN VARCHAR2,
        p_smtp_puerto IN NUMBER,
        p_usuario     IN VARCHAR2,
        p_contrasena  IN VARCHAR2
    ) AS
        l_mail_conn   UTL_SMTP.connection;
    BEGIN
    
        -- Abrir la conexión con el servidor SMTP
        l_mail_conn := UTL_SMTP.open_connection(p_smtp_host, p_smtp_puerto);
        
        -- Saludar al servidor SMTP
        UTL_SMTP.ehlo(l_mail_conn, p_smtp_host);
        
        -- Autenticarse con el usuario y contraseña
        UTL_SMTP.auth(l_mail_conn, p_usuario, p_contrasena, UTL_SMTP.all_schemes);
    
        -- Establecer el remitente
        UTL_SMTP.mail(l_mail_conn, p_desde);
    
        -- Establecer el destinatario
        UTL_SMTP.rcpt(l_mail_conn, p_para);
    
        -- Iniciar el cuerpo del mensaje
        UTL_SMTP.open_data(l_mail_conn);
    
        -- Agregar encabezados (opcional)
        UTL_SMTP.write_data(l_mail_conn, 'Subject: ' || p_asunto || UTL_TCP.crlf);
        UTL_SMTP.write_data(l_mail_conn, 'From: ' || p_desde || UTL_TCP.crlf);
        UTL_SMTP.write_data(l_mail_conn, 'To: ' || p_para || UTL_TCP.crlf);
    
        -- Agregar el mensaje
        UTL_SMTP.write_data(l_mail_conn, p_mensaje || UTL_TCP.crlf);
    
        -- Finalizar el mensaje
        UTL_SMTP.close_data(l_mail_conn);
    
        -- Cerrar la conexión
        UTL_SMTP.quit(l_mail_conn);
        
        DBMS_OUTPUT.PUT_LINE('Correo enviado con exito');
    EXCEPTION
        WHEN utl_smtp.transient_error OR utl_smtp.permanent_error THEN
            BEGIN
              DBMS_OUTPUT.put_line('Error al enviar el correo: ' || SQLERRM);
              UTL_SMTP.QUIT(l_mail_conn);
            EXCEPTION
              WHEN UTL_SMTP.TRANSIENT_ERROR OR UTL_SMTP.PERMANENT_ERROR THEN
                NULL;
            END;
        WHEN OTHERS THEN
            DBMS_OUTPUT.put_line('Error al enviar el correo: ' || SQLERRM);
            RAISE;
    END enviar_correo;

END PkgChicken24;
/

----------------------------------- TRIGGERS --------------------------------------

-- Para manejar el consecutivo de prodbd2
CREATE OR REPLACE TRIGGER PRODUCTO_CONSECUTIVO_1
BEFORE INSERT ON PRODBD2
BEGIN
    SELECT NVL(MAX(CONSECUTIVO)+1, 1) INTO PKGCHICKEN24.CONSECUTIVO_PRODUCTO FROM PRODBD2;
END PRODUCTO_CONSECUTIVO_1;

CREATE OR REPLACE TRIGGER PRODUCTO_CONSECUTIVO_2
BEFORE INSERT ON PRODBD2
FOR EACH ROW
BEGIN
    :NEW.CONSECUTIVO := PKGCHICKEN24.CONSECUTIVO_PRODUCTO;
    PKGCHICKEN24.CONSECUTIVO_PRODUCTO := PKGCHICKEN24.CONSECUTIVO_PRODUCTO + 1;
END PRODUCTO_CONSECUTIVO_2;

-------------------------------------------

-- Trigger para manejar la primary key de la tabla maestro
create or replace TRIGGER ACLAVE1
BEFORE INSERT ON PRODBD2

BEGIN
    SELECT NVL(MAX(CODPRO)+1, 1) INTO PKGCHICKEN24.ACLAVE_PRODUCTO FROM PRODBD2;
END ACLAVE1;

create or replace TRIGGER ACLAVE2
BEFORE INSERT ON PRODBD2
FOR EACH ROW

BEGIN
    :NEW.CODPRO := PKGCHICKEN24.ACLAVE_PRODUCTO;
    PKGCHICKEN24.ACLAVE_PRODUCTO := PKGCHICKEN24.ACLAVE_PRODUCTO + 1;
END ACLAVE2;

-------------------------------------------

-- Auditar los cambios en la tabla transacciones
create or replace TRIGGER AUDITAR_TRANSACCIONES
AFTER INSERT OR UPDATE OR DELETE ON TRANSACCIONES
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'INSERT', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'TRANSACCIONES', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            NULL,
            :NEW.TIPOMOV || ';' || :NEW.OPERACI || ';' ||:NEW.NUMDOC|| ';' ||:NEW.FECMOV|| ';' ||:NEW.CENORI|| ';' ||:NEW.CENDES
            || ';' ||:NEW.CODPRO|| ';' ||:NEW.UNICON|| ';' ||:NEW.PRECIO|| ';' ||:NEW.NOMPRO|| ';' ||:NEW.CANUNI|| ';' ||
            :NEW.CANKIL|| ';' ||:NEW.AU_USUARIO|| ';' ||:NEW.AU_FECHA|| ';' ||:NEW.OBS01|| ';' ||:NEW.OBS02|| ';' ||:NEW.TRANSP
            || ';' ||:NEW.DOMICILIO|| ';' ||:NEW.ZONA);
    ELSIF UPDATING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'UPDATE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'TRANSACCIONES', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.TIPOMOV || ';' || :OLD.OPERACI || ';' ||:OLD.NUMDOC|| ';' ||:OLD.FECMOV|| ';' ||:OLD.CENORI|| ';' ||:OLD.CENDES
            || ';' ||:OLD.CODPRO|| ';' ||:OLD.UNICON|| ';' ||:OLD.PRECIO|| ';' ||:OLD.NOMPRO|| ';' ||:OLD.CANUNI|| ';' ||
            :OLD.CANKIL|| ';' ||:OLD.AU_USUARIO|| ';' ||:OLD.AU_FECHA|| ';' ||:OLD.OBS01|| ';' ||:OLD.OBS02|| ';' ||:OLD.TRANSP
            || ';' ||:OLD.DOMICILIO|| ';' ||:OLD.ZONA,
            :NEW.TIPOMOV || ';' || :NEW.OPERACI || ';' ||:NEW.NUMDOC|| ';' ||:NEW.FECMOV|| ';' ||:NEW.CENORI|| ';' ||:NEW.CENDES
            || ';' ||:NEW.CODPRO|| ';' ||:NEW.UNICON|| ';' ||:NEW.PRECIO|| ';' ||:NEW.NOMPRO|| ';' ||:NEW.CANUNI|| ';' ||
            :NEW.CANKIL|| ';' ||:NEW.AU_USUARIO|| ';' ||:NEW.AU_FECHA|| ';' ||:NEW.OBS01|| ';' ||:NEW.OBS02|| ';' ||:NEW.TRANSP
            || ';' ||:NEW.DOMICILIO|| ';' ||:NEW.ZONA);
    ELSE
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'DELETE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'TRANSACCIONES', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.TIPOMOV || ';' || :OLD.OPERACI || ';' ||:OLD.NUMDOC|| ';' ||:OLD.FECMOV|| ';' ||:OLD.CENORI|| ';' ||:OLD.CENDES
            || ';' ||:OLD.CODPRO|| ';' ||:OLD.UNICON|| ';' ||:OLD.PRECIO|| ';' ||:OLD.NOMPRO|| ';' ||:OLD.CANUNI|| ';' ||
            :OLD.CANKIL|| ';' ||:OLD.AU_USUARIO|| ';' ||:OLD.AU_FECHA|| ';' ||:OLD.OBS01|| ';' ||:OLD.OBS02|| ';' ||:OLD.TRANSP
            || ';' ||:OLD.DOMICILIO|| ';' ||:OLD.ZONA,
            NULL);
    END IF;
END AUDITAR_TRANSACCIONES;

-- Auditar los cambios en la tabla prodbd2
create or replace TRIGGER AUDITAR_PRODBD2
AFTER INSERT OR UPDATE OR DELETE ON PRODBD2
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'INSERT', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'PRODBD2', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            NULL,
            :NEW.CONSECUTIVO|| ';' ||:NEW.CODPRO|| ';' ||:NEW.NOMPRO|| ';' ||:NEW.PRECIO);
    ELSIF UPDATING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'UPDATE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'PRODBD2', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.CONSECUTIVO|| ';' ||:OLD.CODPRO|| ';' ||:OLD.NOMPRO|| ';' ||:OLD.PRECIO,
            :NEW.CONSECUTIVO|| ';' ||:NEW.CODPRO|| ';' ||:NEW.NOMPRO|| ';' ||:NEW.PRECIO);
    ELSE
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'DELETE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'PRODBD2', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.CONSECUTIVO|| ';' ||:OLD.CODPRO|| ';' ||:OLD.NOMPRO|| ';' ||:OLD.PRECIO,
            NULL);
    END IF;
END AUDITAR_PRODBD2;

-- Auditar los cambios en la tabla historico_nompro
create or replace TRIGGER AUDITAR_HISTORICO_NOMPRO
AFTER INSERT OR UPDATE OR DELETE ON HISTORICO_NOMPRO
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'INSERT', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'HISTORICO_NOMPRO', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            NULL,
            :NEW.CODPRO|| ';' ||:NEW.NOMPRO);
    ELSIF UPDATING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'UPDATE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'HISTORICO_NOMPRO', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.CODPRO|| ';' ||:OLD.NOMPRO,
            :NEW.CODPRO|| ';' ||:NEW.NOMPRO);
    ELSE
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'DELETE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'HISTORICO_NOMPRO', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.CODPRO|| ';' ||:OLD.NOMPRO,
            NULL);
    END IF;
END AUDITAR_HISTORICO_NOMPRO;

-- Auditar los cambios en la tabla historico_precios
create or replace TRIGGER AUDITAR_HISTORICO_PRECIOS
AFTER INSERT OR UPDATE OR DELETE ON HISTORICO_PRECIOS
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'INSERT', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'HISTORICO_PRECIOS', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            NULL,
            :NEW.CODPRO|| ';' ||:NEW.PRECIO);
    ELSIF UPDATING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'UPDATE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'HISTORICO_PRECIOS', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.CODPRO|| ';' ||:OLD.PRECIO,
            :NEW.CODPRO|| ';' ||:NEW.PRECIO);
    ELSE
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'DELETE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'HISTORICO_PRECIOS', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.CODPRO|| ';' ||:OLD.PRECIO,
            NULL);
    END IF;
END AUDITAR_HISTORICO_PRECIOS;

-- Auditar los cambios en la tabla inconsistencias
create or replace TRIGGER AUDITAR_INCONSISTENCIAS
AFTER INSERT OR UPDATE OR DELETE ON INCONSISTENCIAS
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'INSERT', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'INCONSISTENCIAS', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            NULL,
            :NEW.CODPRO|| ';' ||:NEW.NOMPRO);
    ELSIF UPDATING THEN
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'UPDATE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'INCONSISTENCIAS', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.CODPRO|| ';' ||:OLD.NOMPRO,
            :NEW.CODPRO|| ';' ||:NEW.NOMPRO);
    ELSE
        INSERT INTO CONTROLLOGS
        VALUES (
            SYSTIMESTAMP, 
            'DELETE', 
            SYS_CONTEXT('USERENV', 'SESSION_USER'), 
            'INCONSISTENCIAS', 
            SYS_CONTEXT('USERENV', 'HOST'), 
            USER,
            :OLD.CODPRO|| ';' ||:OLD.NOMPRO,
            NULL);
    END IF;
END AUDITAR_INCONSISTENCIAS;

-------------------------------------------

-- Trigger para mantener la tabla EstadisticaT
CREATE OR REPLACE TRIGGER CALCULO_V
AFTER INSERT OR UPDATE OR DELETE ON TRANSACCIONES
DECLARE
    MAX_NUM NUMBER;
    MIN_NUM NUMBER;
    TEMP_CODPRO_MAX NUMBER(5);
    TEMP_CODPRO_MIN NUMBER(5);
    CURSOR FECHAS IS
    SELECT TO_CHAR(AU_FECHA, 'YYYY') ano
    FROM TRANSACCIONES GROUP BY TO_CHAR(AU_FECHA, 'YYYY') ORDER BY ano;

BEGIN
    DELETE FROM ESTADISTICAT;
    FOR I IN FECHAS LOOP
        -- Seleccionamos el producto más vendido del año
        SELECT CODPRO, VENTAS INTO TEMP_CODPRO_MAX, MAX_NUM
        FROM (SELECT CODPRO, SUM(CANUNI) VENTAS FROM TRANSACCIONES 
              WHERE TO_CHAR(AU_FECHA, 'YYYY') = I.ANO GROUP BY CODPRO ORDER BY VENTAS DESC)
        WHERE ROWNUM = 1;
        -- Seleccionamos el producto menos vendido del año
        SELECT CODPRO, VENTAS INTO TEMP_CODPRO_MIN, MIN_NUM
        FROM (SELECT CODPRO, SUM(CANUNI) VENTAS FROM TRANSACCIONES 
              WHERE TO_CHAR(AU_FECHA, 'YYYY') = I.ANO GROUP BY CODPRO ORDER BY VENTAS ASC)
        WHERE ROWNUM = 1;
        -- Insertamos los dos registros
        INSERT INTO ESTADISTICAT VALUES (I.ANO, NULL, 'PRODUCTO MÁS VENDIDO', TEMP_CODPRO_MAX, MAX_NUM);
        INSERT INTO ESTADISTICAT VALUES(I.ANO, NULL, 'PRODUCTO MENOS VENDIDO', TEMP_CODPRO_MIN, MIN_NUM);
        FOR J IN (SELECT TO_CHAR(AU_FECHA, 'MM') mes FROM TRANSACCIONES 
                  WHERE TO_CHAR(AU_FECHA, 'YYYY') = I.ANO GROUP BY TO_CHAR(AU_FECHA, 'MM') ORDER BY mes) LOOP
            -- Seleccionamos el producto más vendido del mes en un año
            SELECT CODPRO, VENTAS INTO TEMP_CODPRO_MAX, MAX_NUM
            FROM (SELECT CODPRO, SUM(CANUNI) VENTAS FROM TRANSACCIONES 
                  WHERE TO_CHAR(AU_FECHA, 'YYYY') = I.ANO AND TO_CHAR(AU_FECHA, 'MM') = J.MES GROUP BY CODPRO ORDER BY VENTAS DESC)
            WHERE ROWNUM = 1;
            -- Seleccionamos el producto menos vendido del mes en un año
            SELECT CODPRO, VENTAS INTO TEMP_CODPRO_MIN, MIN_NUM
            FROM (SELECT CODPRO, SUM(CANUNI) VENTAS FROM TRANSACCIONES 
                  WHERE TO_CHAR(AU_FECHA, 'YYYY') = I.ANO AND TO_CHAR(AU_FECHA, 'MM') = J.MES GROUP BY CODPRO ORDER BY VENTAS ASC)
            WHERE ROWNUM = 1;
            INSERT INTO ESTADISTICAT VALUES (I.ANO, J.MES, 'PRODUCTO MÁS VENDIDO', TEMP_CODPRO_MAX, MAX_NUM);
            INSERT INTO ESTADISTICAT VALUES(I.ANO, J.MES, 'PRODUCTO MENOS VENDIDO', TEMP_CODPRO_MIN, MIN_NUM);
        END LOOP;
    END LOOP;
    
END CALCULO_V;

-------------------------------------------

-- Trigger que actualiza los datos por zona de los productos
CREATE OR REPLACE TRIGGER ESTADISTICAS_ZONA
AFTER INSERT OR UPDATE OF ZONA ON TRANSACCIONES
DECLARE
    N_VENTAS NUMBER;
    P_VENTAS NUMBER;
    MAX_PREC NUMBER(15);
    MIN_PREC NUMBER(15);
    PROM_PREC NUMBER(15, 2);
    TOTAL_VENTAS NUMBER;
    PROM_CANUNI NUMBER(15, 2);
    PROM_CANKIL NUMBER(15, 2);
    
BEGIN
    DELETE FROM BREPORZONA;
    SELECT (100/SUM(CANUNI)) INTO P_VENTAS FROM TRANSACCIONES;
    FOR I IN (SELECT ZONA FROM TRANSACCIONES GROUP BY ZONA) LOOP
        SELECT SUM(CANUNI), MAX(PRECIO), MIN(PRECIO), AVG(PRECIO), SUM(PRECIO*CANUNI), AVG(CANUNI), AVG(CANKIL)
        INTO N_VENTAS, MAX_PREC, MIN_PREC, PROM_PREC, TOTAL_VENTAS, PROM_CANUNI, PROM_CANKIL
        FROM TRANSACCIONES WHERE UPPER(NVL(ZONA, 'NO REGISTRADA')) = UPPER(NVL(I.ZONA, 'NO REGISTRADA')) GROUP BY ZONA;
        
        INSERT INTO BREPORZONA VALUES(NVL(I.ZONA, 'NO REGISTRADA'), N_VENTAS, (N_VENTAS*P_VENTAS),
        MAX_PREC, MIN_PREC, PROM_PREC, TOTAL_VENTAS, PROM_CANUNI, PROM_CANKIL);
    END LOOP;
    
END ESTADISTICAS_ZONA;

-------------------------------------------

-- Trigger para registrar los cambios en los precios de los productos
CREATE OR REPLACE TRIGGER HISTORIAL_CAMBIO_PRECIOS
BEFORE UPDATE OF PRECIO ON PRODBD2
FOR EACH ROW
BEGIN
    INSERT INTO CAMBIOS_PRECIOS VALUES(:OLD.CODPRO, :OLD.NOMPRO, :OLD.PRECIO, :NEW.PRECIO);
END HISTORIAL_CAMBIO_PRECIOS;

-------------------------------------------

-- Trigger para no permitir más de 3 inseciones por un usuario en la tabla PRODBD2
CREATE OR REPLACE TRIGGER LIMITAR_INSERCIONES_PRODBD2
AFTER INSERT ON PRODBD2
DECLARE
    num_inserciones NUMBER;
    
BEGIN
    SELECT COUNT(*) INTO num_inserciones
    FROM CONTROLLOGS WHERE USUARIO = USER AND UPPER(RAZONES) = 'INSERT';
    
    IF num_inserciones > 3 THEN
        RAISE_APPLICATION_ERROR(-20001, 'El usuario actual no puede realizar más inserciones a la tabla prodbd2');
    END IF;
    
END LIMITAR_INSERCIONES_PRODBD2;

-------------------------------------------

-- Trigger para obtener los 8 peores productos en ventas
create or replace TRIGGER THEBESTX
AFTER INSERT OR UPDATE ON TRANSACCIONES
BEGIN
    PkgChicken24.GET_PEORES_PRODUCTOS;
END THEBESTX;

-------------------------------------------

-- Creamos la secuencia para la tabla logusuarios
CREATE SEQUENCE SEQUENCIA_USUARIO
START WITH 1 INCREMENT BY 1;

-- Creamos el trigger que mantiene a los usuarios que hay en transacciones
create or replace TRIGGER GET_USUARIOS
AFTER INSERT OR UPDATE OF AU_USUARIO ON TRANSACCIONES
DECLARE
    CONTEO NUMBER;
BEGIN

    FOR REC IN (
                SELECT UPPER(AU_USUARIO) NOMBRE FROM TRANSACCIONES
                GROUP BY UPPER(AU_USUARIO)
    ) LOOP
        SELECT COUNT(*) INTO CONTEO FROM USUARIOS WHERE NOMBRE = REC.NOMBRE;
        IF CONTEO = 0 THEN
            INSERT INTO USUARIOS VALUES (REC.NOMBRE);
        END IF;
    END LOOP;
END GET_USUARIOS;

-- Creamos el trigger que agrega los usuarios que previamente no aparecian en la tabla usuarios
create or replace TRIGGER SET_VALOR_LOGUSUARIOS
BEFORE INSERT ON USUARIOS
FOR EACH ROW
BEGIN
    INSERT INTO LOGUSUARIO VALUES (
        SEQUENCIA_USUARIO.NEXTVAL,
        :NEW.NOMBRE,
        SYSDATE,
        SYS_CONTEXT('USERENV', 'SESSION_USER'),
         SYS_CONTEXT('USERENV', 'OS_USER'),
        SYS_CONTEXT('USERENV', 'IP_ADDRESS'),
        SYS_CONTEXT('USERENV', 'HOST')
    );
END SET_VALOR_LOGUSUARIOS;

-------------------------------------------

-- Creamos el trigger que solo permite que hayan 3 devoluciones en una zona en una fecha y hora especificas
create or replace TRIGGER MAX_3_DEVOLUCIONES
BEFORE INSERT OR UPDATE OF AU_USUARIO,FECMOV,AU_HORA ON TRANSACCIONES
FOR EACH ROW
DECLARE
    CONTADOR INTEGER;
    LIMITE INTEGER := 3;
BEGIN
    SELECT COUNT(*) INTO CONTADOR
    FROM TRANSACCIONES WHERE UPPER(OBS01) LIKE '%DEVOLUCION%'
    AND AU_USUARIO = :NEW.AU_USUARIO
    AND EXTRACT(YEAR FROM FECMOV) = EXTRACT(YEAR FROM :NEW.FECMOV)
    AND AU_HORA = :NEW.AU_HORA;

    IF CONTADOR >= LIMITE THEN
        RAISE_APPLICATION_ERROR(-20008, 'EL CLIENTE YA HA REALIZADO MAS DE 3 DEVOLUCIONES');
    END IF;
END MAX_3_DEVOLUCIONES;

-------------------------------------------

-- Trigger que mantiene las estadisticas de devoluciones por producto y zona
create or replace TRIGGER ESTADISTICA_DEVOLUCIONES
AFTER INSERT OR UPDATE ON TRANSACCIONES
BEGIN
    DELETE FROM DEVOLUCIONES_ZONA;
        FOR REC IN (SELECT 
                CODPRO, 
                ZONA, 
                COUNT(*) NUMERO_DEVOLUCIONES, 
                SUM(CANKIL) TOTAL_KILOS, 
                SUM(PRECIO) TOTAL_DINERO,
                AVG(CANKIL) AVG_TOTAL_KILOS,
                AVG(PRECIO) AVG_TOTAL_DINERO
            FROM TRANSACCIONES
            WHERE UPPER(OBS01) LIKE '%DEVOLUCION%'
            GROUP BY CODPRO, ZONA) LOOP
            INSERT INTO DEVOLUCIONES_ZONA VALUES (
                REC.CODPRO, 
                REC.ZONA, 
                REC.NUMERO_DEVOLUCIONES, 
                REC.TOTAL_KILOS, 
                REC.TOTAL_DINERO, 
                REC.AVG_TOTAL_KILOS,
                REC.AVG_TOTAL_DINERO
            );
        END LOOP;
END ESTADISTICA_DEVOLUCIONES;

-------------------------------------------

-- Trigger para el bloqueo de un usuario que intente hacer un borrado en PRODBD2
create or replace TRIGGER BLOQUEO_BORRADO_PRODBD2
BEFORE DELETE ON PRODBD2
FOR EACH ROW
BEGIN
    RAISE_APPLICATION_ERROR(-20008, 'NO SE PUEDEN BORRAR REGISTROS EN LA TABLA PRODBD2');
END BLOQUEO_BORRADO_PRODBD2;

-------------------------------------------

/* Envia un correo al usuario administrador cuando un usuario 
haga más de tres actualizaciones o más de 5 inserciones */

-- Damos permiso al usuario actual los paquetes necesarios para enviar un correo (se debe hacer desde la conexion a sys)
GRANT EXECUTE ON SYS.UTL_SMTP TO RPUSER;
GRANT EXECUTE ON SYS.UTL_TCP TO RPUSER;

-- Damos el permiso al usuario para poder conectarse a tal servidor en los puertos del 2525 al 8025 (se debe hacer desde la conexion a sys)
BEGIN
    -- Crear una ACL para permitir el acceso a la red
    DBMS_NETWORK_ACL_ADMIN.CREATE_ACL(
        acl         => 'my_smtp2go_acl.xml',
        description => 'ACL for SMTP access',
        principal   => 'RPUSER', -- Reemplaza con tu usuario de base de datos
        is_grant    => TRUE,
        privilege   => 'connect'
    );

    -- Asignar el privilegio 'resolve' para permitir la resolución de nombres de host
    DBMS_NETWORK_ACL_ADMIN.ADD_PRIVILEGE(
        acl        => 'my_smtp2go_acl.xml',
        principal  => 'RPUSER',
        is_grant   => TRUE,
        privilege  => 'resolve'
    );

    -- Asignar la ACL al host SMTP y puerto específico
    DBMS_NETWORK_ACL_ADMIN.ASSIGN_ACL(
        acl  => 'my_smtp2go_acl.xml',
        host => 'mail.smtp2go.com',
        lower_port => 2525,
        upper_port => 8025
    );

    COMMIT;
END;
/

-- Trigger que detecta cuantos cambios ha hecho un usuario y manda un correo dependiendo del numero de estos
CREATE OR REPLACE TRIGGER ALERTA_CORREO
AFTER INSERT OR UPDATE ON TRANSACCIONES
DECLARE
    N_INSERTS NUMBER;
    N_UPDATES NUMBER;
    
BEGIN
    
    /* Encontramos en la tabla controllogs el numero de las modificaciones de dicho usuario
    en la tabla transacciones*/
    SELECT COUNT(*) INTO N_INSERTS FROM CONTROLLOGS
    WHERE USUARIO = USER AND UPPER(RAZONES) = 'INSERT' AND UPPER(NOMBRE_TABLA) = 'TRANSACCIONES';
    SELECT COUNT(*) INTO N_UPDATES FROM CONTROLLOGS
    WHERE USUARIO = USER AND UPPER(RAZONES) = 'UPDATE' AND UPPER(NOMBRE_TABLA) = 'TRANSACCIONES';
    
    IF N_INSERTS > 3 AND INSERTING THEN
        PkgChicken24.enviar_correo(
            p_desde       => 'remitente@ejemplo.com',
            p_para        => 'destinatario@ejemplo.com',
            p_asunto      => 'Alerta - Base de datos',
            p_mensaje     => 'El usuario ' || USER || ' ha hecho más de 3 inserciones en la tabla transacciones',
            p_smtp_host   => 'mail.smtp2go.com',
            p_smtp_puerto => 2525,
            p_usuario => '<SMTP_USER>',
            p_contrasena => '<SMTP_PASSWORD>'
        );
    END IF;
    IF N_UPDATES > 5 AND UPDATING THEN
        PkgChicken24.enviar_correo(
            p_desde       => 'remitente@ejemplo.com',
            p_para        => 'destinatario@ejemplo.com',
            p_asunto      => 'Alerta - Base de datos',
            p_mensaje     => 'El usuario ' || USER || ' ha hecho más de 5 actualizaciones en la tabla transacciones',
            p_smtp_host   => 'mail.smtp2go.com',
            p_smtp_puerto => 2525,
            p_usuario => '<SMTP_USER>',
            p_contrasena => '<SMTP_PASSWORD>'
        );
    END IF;
        
END ALERTA_CORREO;