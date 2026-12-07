use imscp;

set @db_destino='__DBDESTINO__';
set @host_destino='__HOSTDESTINO__';
SELECT 
	concat('sudo mysqldump --defaults-extra-file=__HOME_ORIGEN__/db/.panel.cnf --databases ', sd.sqld_name,' --skip-dump-date --add-drop-table --disable-keys --extended-insert --hex-blob | \\',char(10)
        ,'sed s/', sd.sqld_name,'/',@db_destino,'/g > __HOME_ORIGEN__/db/',@db_destino,'.sql 
ssh __USUARIO__@',@host_destino,'.__DOMINIO__ sudo mysql --defaults-extra-file=/home/__USUARIO__/db/.isp.cnf ',@db_destino,' < __HOME_ORIGEN__/db/',@db_destino,'.sql')
from `domain` as d
inner join sql_database sd on sd.domain_id = d.domain_id
where d.domain_status ='ok';