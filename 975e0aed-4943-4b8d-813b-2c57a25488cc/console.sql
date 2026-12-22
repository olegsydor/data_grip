create or replace view blaze7.user_configuration as
select te."Name"                                  "Entity Name",
       tu."Username"                              "User Name",
       concat(tp."FirstName", ' ', tp."LastName") "Full Name",
       tp."Email1"                                "Email",
       case tu."StatusCode"
           when 0 then 'PndActive'
           when 1 then 'Active'
           when 2 then 'Disabled'
           when 3 then 'Suspended' end            "Status Code",
       case tu."DashOMS"
           when 1 then 'Dash OMS only'
           when 2 then 'Classic and Dash OMS' end "Access Permission",
       tu."CreateDate" as                         "Create Date"
from gnat_configuration."TUser" tu
         inner join gnat_configuration."TEntity" te on te."ID" = tu."EntityID"
         left join gnat_configuration."TPerson" tp on tp."PersonId" = tu."PersonID"
where tu."DashOMS" in (1, 2)

."TUser"