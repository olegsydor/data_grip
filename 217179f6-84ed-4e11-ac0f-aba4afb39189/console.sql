select te.Name                                    "Entity Name",
       tu.Username                                "User Name",
       concat(tp.FirstName, ' ', tp.LastName)     "Full Name",
       tp.Email1                                  "Email",
       case tu.StatusCode
           when 0 then 'PndActive'
           when 1 then 'Active'
           when 2 then 'Disabled'
           when 3 then 'Suspended' end            "Status Code",
       case tu.DashOMS
           when 1 then 'Dash OMS only'
           when 2 then 'Classic and Dash OMS' end "Access Permission",
       tu.CreateDate                              "Create Date"
--  select tu.StatusCode, *
from FlexConfig.dbo.TUser tu with (nolock)
         inner join FlexConfig.dbo.TEntity te with (nolock) on te.ID = tu.EntityID
         left join FlexConfig.dbo.TPerson tp with (nolock) on tp.PersonId = tu.PersonID
where tu.DashOMS in (1, 2)
  and te.Name = 'Bay Crest Partners LLC'
order by 1, 2


