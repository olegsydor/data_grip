drop view if exists blaze7.v_user_configuration;
create or replace view blaze7.v_user_configuration as
select e.entity_id,
       e.entity_name,
       u.username,
       p.first_name,
       p.last_name,
       u.email,
       u.user_status
FROM blaze7_configuration."user" u
         INNER JOIN blaze7_configuration.entity e
                    ON e.entity_id = u.entity_id
         LEFT JOIN blaze7_configuration.user_personal_data p
                   ON p.user_id = u.user_id;