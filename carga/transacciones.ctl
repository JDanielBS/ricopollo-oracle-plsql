load data 
CHARACTERSET UTF8
infile 'plano0017.TXT' "str '\r\n'"
append
into table TRANSACCIONES
fields terminated by ';'
OPTIONALLY ENCLOSED BY '"' AND '"'
trailing nullcols
           ( TIPOMOV CHAR(4000),
             OPERACI,
             NUMDOC CHAR(4000),
             FECMOV DATE "MM/DD/YY",
             CENORI CHAR(4000),
             CENDES CHAR(4000),
             CODPRO,
             UNICON CHAR(4000),
             PRECIO,
             NOMPRO CHAR(4000),
             CANUNI,
             CANKIL,
             AU_USUARIO CHAR(4000),
             AU_FECHA DATE "MM/DD/YY",
             AU_HORA CHAR(4000),
             OBS01 CHAR(4000),
             OBS02 CHAR(4000),
             TRANSP CHAR(4000),
             DOMICILIO CHAR(4000),
             ZONA CHAR(4000)
           )
