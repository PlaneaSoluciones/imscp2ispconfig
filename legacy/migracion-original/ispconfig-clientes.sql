use dbispconfig;

#select concat('',email,',',contact_name,'')  
select email,contact_name 
from client 
WHERE parent_client_id != 0   
order by contact_name ASC; 