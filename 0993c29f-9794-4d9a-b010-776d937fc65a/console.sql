-- https://dashfinancial.atlassian.net/browse/DS-12473

select *
from dash360.report_ihs_markit_606a_jpm_execution_report(p_trading_firm_ids => array ['jpmemm'],
                                                         p_start_date_id => 20261101, p_end_date_id => 20261130);


-- DROP FUNCTION dash360.report_ihs_markit_606a_jpm_execution_report(int4, int4, _varchar, _int8);

CREATE OR REPLACE FUNCTION trash.report_ihs_markit_606a_jpm_execution_report(p_start_date_id integer DEFAULT NULL::integer,
                                                                               p_end_date_id integer DEFAULT NULL::integer,
                                                                               p_trading_firm_ids character varying[] DEFAULT '{}'::character varying[],
                                                                               p_account_ids bigint[] DEFAULT '{}'::bigint[])
    RETURNS TABLE
            (
                export_row text
            )
    LANGUAGE plpgsql
AS
$function$
    -- SY 20260826 https://dashfinancial.atlassian.net/browse/DS-11929 exec_type'G' has been added
-- SO 20261214 https://dashfinancial.atlassian.net/browse/DS-12473 performance improvement
DECLARE
    select_stmt         text;
    sql_params          text;
    l_row_cnt           integer;
    l_start_date_id     integer;
    l_end_date_id       integer;
    l_gtc_start_date_id integer;
    l_load_id           integer;
    l_step_id           integer;

begin

    /*  https://dashfinancial.atlassian.net/browse/DEVREQ-1153
      *  20200210  SDN:  Shannon:  Could  you  modify  the  JPM  Execution  report  so  that  the  delimiter  is  a  comma  instead  of  a  pipe?
      They  have  requested  it  be  sent  this  way  going  forward  so  the  360  report  needs  to  be  changed.
      *  20200216  SDN:  Shannon:    They  would  like  the  format  for  dates  changed  to  DD/MM/YYYY  format.    The  current  format  is  YYYY/MM/DD
      They  have  requested  it  be  sent  this  way  going  forward  so  the  360  report  needs  to  be  changed.
      *  2024031  SDN:  Made  perf  improvement.  Query  was  split  into  several  temp  tables.
      **/

    select nextval('public.load_timing_seq') into l_load_id;
    l_step_id := 1;

    select public.load_log(l_load_id, l_step_id, 'dash360.report_ihs_markit_606a_jpm_execution_report  STARTED tst ===',
                           0, 'O')
    into l_step_id;


    if p_start_date_id is not null and p_end_date_id is not null
    then
        l_start_date_id := p_start_date_id;
        l_end_date_id := p_end_date_id;
    else
        l_start_date_id := (to_char(NOW(), 'YYYYMMDD'))::integer;
        l_end_date_id := (to_char(NOW(), 'YYYYMMDD'))::integer;
    end if;

    l_gtc_start_date_id :=
            to_char((to_date(l_start_date_id::varchar, 'YYYYMMDD')::date - interval '12  month'), 'YYYYMMDD');

    select public.load_log(l_load_id, l_step_id, left('  trading_firm_ids  =  ' || p_trading_firm_ids::varchar, 200), 0,
                           'O')
    into l_step_id;
    select public.load_log(l_load_id, l_step_id, left(' account_ids = ' || p_account_ids::varchar, 200), 0, 'O')
    into l_step_id;
    select public.load_log(l_load_id, l_step_id,
                           '  Period:  l_start_date_id  =  ' || l_start_date_id::varchar || ',  l_end_date_id  =  ' ||
                           l_end_date_id::varchar, 0, 'O')
    into l_step_id;


    --  accounts  parallel  temp  table
    execute 'DROP  TABLE  IF  EXISTS  tmp_606_jpm_accounts;';
    create temp table tmp_606_jpm_accounts
--         with (parallel_workers = 4)
--         ON COMMIT drop
    as
    select ac.account_id, ac.trading_firm_id
    from dwh.d_account ac
    where 1 = 1
      and (ac.trading_firm_id = any (:p_trading_firm_ids)
        or
           ac.account_id = any (:p_account_ids)
        )
    --and  ac.cat_report_on_behalf_of  =  coalesce(l_is_cat_obo_account,  ac.cat_report_on_behalf_of)
    --and  case  when  l_is_cat_obo_account  is  not  null  then  ac.cat_report_on_behalf_of  =  l_is_cat_obo_account  else  true  end
    ;
    GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
    raise NOTICE 'l_row_cnt  =  %  ', l_row_cnt;

    execute 'analyze  tmp_606_jpm_accounts';

    select public.load_log(l_load_id, l_step_id, 'Accounts  inserted  into  tmp', l_row_cnt, 'I')
    into l_step_id;

    --  street  FYC  temp  table
    execute 'DROP  TABLE  IF  EXISTS  tmp_606_jpm_fyc_both_ord;';
    create temp table tmp_606_jpm_fyc_both_ord
        --         with (parallel_workers = 4)
--                                                ON COMMIT drop
    as
    select fyc.*
    from (select f.order_id
               , f.status_date_id
               , f.instrument_type_id
               , f.is_parent
               , f.parent_order_id
               , ac.trading_firm_id
               , to_char(f.routed_time, 'YYYYMMDD')::integer as order_routed_date_id
          from tmp_606_jpm_accounts ac
                   join lateral
              (
              select f.order_id
                   , f.status_date_id
                   , f.instrument_type_id
                   , case when f.parent_order_id is null then 1 else 0 end as is_parent
                   , f.parent_order_id
                   , f.routed_time
              from data_marts.f_yield_capture f
              where f.account_id = ac.account_id
                and f.status_date_id between :l_start_date_id and :l_end_date_id --20200301  and  20200331
              --and  f.parent_order_id  is  not  null
              ) f on true
          where 1 = 1) fyc;


    GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
    raise NOTICE 'l_row_cnt  =  %  ', l_row_cnt;

    execute 'analyze  tmp_606_jpm_fyc_both_ord';

    --execute  'DROP  TABLE  IF  EXISTS  trash.sdn_tmp_606_jpm_fyc_both_ord;';
    --create  table  trash.sdn_tmp_606_jpm_fyc_both_ord  as  select  *  from  tmp_606_jpm_fyc_both_ord;


    select public.load_log(l_load_id, l_step_id, 'Both  FYC  orders  insert  into  tmp', l_row_cnt, 'I')
    into l_step_id;

CREATE TEMP TABLE tmp_606_jpm_str_ord
WITH (parallel_workers = 4)
AS
SELECT f.status_date_id,
       f.trading_firm_id,
       so.create_date_id,
       so.create_time,
       po.client_order_id       AS parent_client_order_id,
       so.client_order_id,
       so.parent_order_id,
       so.order_id,
       so.side,
       so.order_qty,
       so.exec_instruction,
       so.price,
       so.stop_price,
       so.ex_destination,
       so.exchange_id,
       so.multileg_reporting_type,
       so.order_type_id,
       so.fix_message_id,
       so.instrument_id,
       f.instrument_type_id,
       so.sub_strategy_id,
       so.sub_strategy_desc,
       so.strtg_decision_reason_code,
       so.open_close,
       so.time_in_force_id,
       so.account_id,
       so.client_id_text,
       fx.so_cmta               AS cmta,
       so.opt_exec_broker_id,
       fx.so_ex_dest            AS fx_ex_destination,
       fx.so_target_location_id AS target_location_id

FROM tmp_606_jpm_fyc_both_ord f

JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN :l_start_date_id
                             AND :l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2')

JOIN LATERAL (
    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = f.parent_order_id
          AND po.create_date_id BETWEEN :l_start_date_id
                                    AND :l_end_date_id
        LIMIT 1
    )

    UNION ALL

    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = f.parent_order_id
          AND po.create_date_id >= :l_gtc_start_date_id
          AND po.create_date_id < :l_start_date_id
        LIMIT 1
    )

    LIMIT 1
) po ON TRUE

LEFT JOIN LATERAL (
    SELECT j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fix_capture.fix_message_json j
    WHERE j.fix_message_id = so.fix_message_id
      AND j.date_id = so.create_date_id
      AND j.date_id BETWEEN :l_start_date_id
                        AND :l_end_date_id
    LIMIT 1
) fx ON TRUE

WHERE f.is_parent = 0;

    GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
    raise NOTICE 'l_row_cnt  =  %  ', l_row_cnt;

    execute 'analyze  tmp_606_jpm_str_ord';

    select public.load_log(l_load_id, l_step_id, '  Street  orders  insert  into  tmp', l_row_cnt, 'I')
    into l_step_id;

    --execute  'DROP  TABLE  IF  EXISTS  trash.sdn_tmp_606_jpm_str_ord;';
    --create  table  trash.sdn_tmp_606_jpm_str_ord  as  select  *  from  tmp_606_jpm_str_ord;


    --  parent  orders  temp  table
    execute 'DROP  TABLE  IF  EXISTS  tmp_606_jpm_par_ord;';
 CREATE TEMP TABLE tmp_606_jpm_par_ord
WITH (parallel_workers = 4)
AS
SELECT f.status_date_id,
       f.trading_firm_id,
       po.create_date_id,
       po.create_time,
       po.client_order_id       AS parent_client_order_id,
       NULL::varchar            AS client_order_id,
       po.order_id,
       po.side,
       po.order_qty,
       po.exec_instruction,
       po.price,
       po.stop_price,
       po.ex_destination,
       po.exchange_id,
       po.multileg_reporting_type,
       po.order_type_id,
       po.fix_message_id,
       po.instrument_id,
       f.instrument_type_id,
       po.sub_strategy_id,
       po.sub_strategy_desc,
       po.strtg_decision_reason_code,
       po.open_close,
       po.time_in_force_id,
       po.account_id,
       po.client_id_text,
       fx.po_cmta               AS cmta,
       po.opt_exec_broker_id,
       fx.po_ex_dest            AS fx_ex_destination,
       fx.po_target_location_id AS target_location_id

FROM tmp_606_jpm_fyc_both_ord f

JOIN LATERAL (
    (
        SELECT po.*
        FROM dwh.client_order po
        WHERE po.order_id = f.order_id
          AND po.parent_order_id IS NULL
          AND po.create_date_id BETWEEN :l_start_date_id
                                    AND :l_end_date_id
          AND po.create_date_id >= :l_gtc_start_date_id
          AND po.trans_type <> 'F'
          AND po.multileg_reporting_type IN ('1', '2')
        LIMIT 1
    )

    UNION ALL

    (
        SELECT po.*
        FROM dwh.client_order po
        WHERE po.order_id = f.order_id
          AND po.parent_order_id IS NULL
          AND po.create_date_id >= :l_gtc_start_date_id
          AND po.create_date_id < :l_start_date_id
          AND po.create_date_id <= :l_end_date_id
          AND po.trans_type <> 'F'
          AND po.multileg_reporting_type IN ('1', '2')
        LIMIT 1
    )

    LIMIT 1
) po ON TRUE

LEFT JOIN LATERAL (
    SELECT j.fix_message ->> '439' AS po_cmta,
           j.fix_message ->> '100' AS po_ex_dest,
           j.fix_message ->> '143' AS po_target_location_id
    FROM fix_capture.fix_message_json j
    WHERE j.fix_message_id = po.fix_message_id
      AND j.date_id BETWEEN f.order_routed_date_id
                        AND po.create_date_id
      AND j.date_id BETWEEN :l_gtc_start_date_id
                        AND :l_end_date_id
    LIMIT 1
) fx ON TRUE

WHERE f.is_parent = 1;

    GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
    raise NOTICE 'l_row_cnt  =  %  ', l_row_cnt;

    execute 'analyze  tmp_606_jpm_par_ord';

    select public.load_log(l_load_id, l_step_id, '  Parent  orders  insert  into  tmp', l_row_cnt, 'I')
    into l_step_id;

ANALYZE tmp_606_jpm_str_ord;
    --  street  ord  statuses  temp  table
    execute 'DROP  TABLE  IF  EXISTS  tmp_606_jpm_str_status;';
   CREATE TEMP TABLE tmp_606_jpm_str_status
WITH (parallel_workers = 4)
-- ON COMMIT DROP
    AS

SELECT ex.exec_date_id,
       ex.exec_time,
       ex.order_id,
       ex.exec_id,
       COALESCE(tr.exch_exec_id, ex.exch_exec_id) AS exch_exec_id,
       ex.exec_broker,
       ex.contra_broker,
       ex.exec_type,
       ex.order_status,
       ex.last_qty,
       ex.last_px,
       ex.leaves_qty,
       ex.cum_qty,
       COALESCE(tr.is_busted, ex.is_busted) AS is_busted,
       ex.bust_qty,
       ex.last_mkt,
       ex.exchange_id,
       e.mic_code::varchar AS mic_code,
       ex.secondary_order_id,
       ex.secondary_exch_exec_id,
       ex.account_id,
       ex.fix_message_id,
       ex.auction_id,
       ex.match_qty,
       ex.match_px,
       ex.internal_component_type,
       os.order_status_description,
       et.exec_type_description,

       CASE
           WHEN ex.order_status = '1' THEN 'L'
           WHEN ex.order_status = '2' THEN 'F'
           WHEN ex.exec_type IN ('F', 'G') THEN 'F'
           WHEN ex.order_status = '4' THEN 'C'
           WHEN ex.order_status = '5' THEN 'C'
           WHEN ex.order_status = '8' THEN 'Rj'
       END AS ord_status,

       ex.trade_liquidity_indicator,

       -- economics
       tr.payment_for_order_flow_received,
       tr.payment_for_profit_sharing_received,
       tr.rebate_received_for_order_execution,
       tr.fee_paid_for_order_execution,
       tr.net_fee_rebate,
       tr.net_amount_paid_received,
       tr.net_rate_per_share,

       -- for trades filter
       tr.trade_record_id,
       tr.cmta AS ftr_cmta,
       tr.exec_broker AS ftr_exec_broker

FROM tmp_606_jpm_str_ord s

-- JOIN dwh.execution ex
--     ON ex.order_id = s.order_id
--    AND ex.exec_date_id = s.status_date_id
--    AND ex.exec_date_id BETWEEN :l_start_date_id
--                            AND :l_end_date_id
--    AND (
--           ex.order_status IN ('1', '2', '4', '5', '8')
--        OR ex.exec_type IN ('F', 'G')
--    )
--    AND ex.exec_type <> 'y'
--    AND ex.is_parent_level = FALSE
JOIN LATERAL (
    SELECT ex.exec_date_id,
           ex.exec_time,
           ex.order_id,
           ex.exec_id,
           ex.exch_exec_id,
           ex.exec_broker,
           ex.contra_broker,
           ex.exec_type,
           ex.order_status,
           ex.last_qty,
           ex.last_px,
           ex.leaves_qty,
           ex.cum_qty,
           ex.is_busted,
           ex.bust_qty,
           ex.last_mkt,
           ex.exchange_id,
           ex.secondary_order_id,
           ex.secondary_exch_exec_id,
           ex.account_id,
           ex.fix_message_id,
           ex.auction_id,
           ex.match_qty,
           ex.match_px,
           ex.internal_component_type,
           ex.trade_liquidity_indicator

    FROM dwh.execution ex

    WHERE ex.order_id = s.order_id
      AND ex.exec_date_id = s.status_date_id
      AND ex.exec_date_id BETWEEN :l_start_date_id
                              AND :l_end_date_id
      AND (
             ex.order_status IN ('1', '2', '4', '5', '8')
          OR ex.exec_type IN ('F', 'G')
      )
      AND ex.exec_type <> 'y'
      AND ex.is_parent_level = FALSE

    OFFSET 0
) ex ON TRUE
LEFT JOIN LATERAL (
    SELECT MIN(tr.is_busted) AS is_busted,
           MAX(tr.cmta) AS cmta,
           MAX(tr.exec_broker) AS exec_broker,
           MAX(tr.exch_exec_id) AS exch_exec_id,
           MAX(tr.trade_record_id) AS trade_record_id,

           SUM(ec.payment_for_order_flow_received)
               AS payment_for_order_flow_received,

           SUM(ec.payment_for_profit_sharing_received)
               AS payment_for_profit_sharing_received,

           SUM(ec.rebate_received_for_order_execution)
               AS rebate_received_for_order_execution,

           SUM(ec.fee_paid_for_order_execution)
               AS fee_paid_for_order_execution,

           SUM(ec.net_fee_rebate)
               AS net_fee_rebate,

           SUM(ec.net_amount_paid_received)
               AS net_amount_paid_received,

           AVG(ec.net_rate_per_share)
               AS net_rate_per_share

    FROM dwh.flat_trade_record tr

    LEFT JOIN eod_reports.ihs_markit_606_economic_fields ec
        ON ec.trade_record_id = tr.trade_record_id
       AND ec.date_id = tr.date_id
       AND ec.date_id BETWEEN :l_start_date_id
                          AND :l_end_date_id

    WHERE ex.exec_type IN ('F', 'G')
      AND tr.date_id BETWEEN :l_start_date_id
                         AND :l_end_date_id
      AND tr.date_id = ex.exec_date_id
      AND tr.order_id = s.parent_order_id
      AND tr.secondary_order_id = s.client_order_id
      AND tr.secondary_exch_exec_id = ex.exch_exec_id
      AND tr.is_busted = 'N'


) tr ON TRUE

LEFT JOIN dwh.d_exec_type et
    ON ex.exec_type = et.exec_type

LEFT JOIN dwh.d_exchange e
    ON ex.exchange_id = e.exchange_id
   AND e.is_active = TRUE

LEFT JOIN dwh.d_order_status os
    ON ex.order_status::varchar = os.order_status;

    GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
    raise NOTICE 'l_row_cnt  =  %  ', l_row_cnt;
ANALYZE tmp_606_jpm_fyc_both_ord;
ANALYZE tmp_606_jpm_str_ord;
ANALYZE tmp_606_jpm_par_ord;
    create index on tmp_606_jpm_str_status (order_id);
    execute 'analyze  tmp_606_jpm_str_status';
select * from tmp_606_jpm_str_status
    select public.load_log(l_load_id, l_step_id, '  Street  ord  statuses  insert  into  tmp', l_row_cnt, 'I')
    into l_step_id;


    --  parent  statuses  temp  table
    execute 'DROP  TABLE  IF  EXISTS  tmp_606_jpm_par_status;';
    CREATE TEMP TABLE tmp_606_jpm_par_status
        WITH (parallel_workers = 4)
-- ON COMMIT DROP
    AS

    SELECT ex.exec_time,
           ex.order_id,
           ex.order_status

    FROM tmp_606_jpm_par_ord s

             JOIN LATERAL (
        SELECT ex.exec_time,
               ex.order_id,
               ex.order_status

        FROM dwh.execution ex

        WHERE ex.order_id = s.order_id
          AND ex.exec_date_id = s.status_date_id
          AND ex.exec_date_id BETWEEN :l_start_date_id
            AND :l_end_date_id
          AND ex.order_status IN ('5', '8')
          AND ex.is_parent_level = TRUE

        OFFSET 0
        ) ex ON TRUE;

    GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
    raise NOTICE 'l_row_cnt  =  %  ', l_row_cnt;

    execute 'analyze  tmp_606_jpm_par_status';

    select public.load_log(l_load_id, l_step_id, '  Parent  statuses  insert  into  tmp', l_row_cnt, 'I')
    into l_step_id;


    execute 'DROP  TABLE  IF  EXISTS  tmp_606_jpm_src;';
    create temp table tmp_606_jpm_src with (parallel_workers = 4)
--                                       ON COMMIT drop
        as
    select --to_char(to_date(po.status_date_id::varchar,'YYYYMMDD'),  'YYYY-MM-DD')::varchar  as  trade_date
              to_char(to_date(po.status_date_id::varchar, 'YYYYMMDD'), 'DD/MM/YYYY')::varchar    as trade_date
               --,  to_char(to_date(po.create_date_id::varchar,'YYYYMMDD'),  'YYYY-MM-DD')::varchar  as  order_creation_date
               , to_char(to_date(po.create_date_id::varchar, 'YYYYMMDD'), 'DD/MM/YYYY')::varchar as order_creation_date
               , to_char(po.create_time, 'HH24:MI:SS.MS')::varchar                               as order_creation_time
               , po.parent_client_order_id                                                       as parent_order_id
               , po.client_order_id                                                              as order_id
               --,  coalesce(ed.real_exchange_id,  po.ex_destination)  as  directed_venye
               , po.ex_destination
               , po.instrument_id
               , po.instrument_type_id
               --,  null  as  execution_strategy_name  --  applied  for  street  level  orders???
               , po.sub_strategy_id
               , po.sub_strategy_desc
               , po.strtg_decision_reason_code
               --,  coalesce(e.real_exchange_id,  po.exchange_id)  as  destination_id
               , po.exchange_id
               , po.side
               , po.open_close
               , po.order_qty
               , po.price
               , po.stop_price
               , po.order_type_id
               , po.exec_instruction
               , po.multileg_reporting_type
               , po.time_in_force_id
               , po.account_id
               , po.trading_firm_id
               , null::varchar                                                                   as order_status
               , null::varchar                                                                   as action_date
               , null::varchar                                                                   as action_time
               , null::varchar                                                                   as action_id
               , null::bpchar                                                                    as is_busted
               , null::integer                                                                   as action_qty
               , null::numeric                                                                   as execution_price
               , null::varchar                                                                   as mic_code
               , null::varchar                                                                   as last_mkt_mic
               , e.real_exchange_id
               , null                                                                            as trade_liquidity_indicator
               , po.client_id_text
               , 'N'::varchar                                                                    as further_routable_flag
               , 'N'::varchar                                                                    as ioi_flag
               , (case
                      when ps.order_status = '5' then to_char(ps.exec_time, 'YYYY-MM-DD  HH24:MI:SS.MS')
                      else null end)::varchar                                                    as order_modified_ts
               , '0.0000'::varchar                                                               as payment_for_order_flow_received
               , '0.0000'::varchar                                                               as payment_for_profit_sharing_received
               , '0.0000'::varchar                                                               as rebate_received_for_order_execution
               , '0.0000'::varchar                                                               as fee_paid_for_order_execution
               , '0.0000'::varchar                                                               as net_fee_rebate
               , '0.0000'::varchar                                                               as net_amount_paid_received
               , '0.0000'::varchar                                                               as net_rate_per_share
               , 'Y'                                                                             as is_parent
               , po.cmta
               , null                                                                            as ftr_cmta
               , po.opt_exec_broker_id
               , po.fx_ex_destination
               , po.target_location_id
          from tmp_606_jpm_par_ord po
                   left join tmp_606_jpm_par_status ps
                             ON po.order_id = ps.order_id
                   left join dwh.d_exchange e
                             ON po.exchange_id = e.exchange_id and e.is_active = true
          where coalesce(ps.order_status, '-1') <> '8';

    EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
--     insert into tmp_606_jpm_src
    select                                --to_char(to_date(so.status_date_id::varchar,'YYYYMMDD'),  'YYYY-MM-DD')::varchar  as  trade_date
        to_char(to_date(so.status_date_id::varchar, 'YYYYMMDD'), 'DD/MM/YYYY')::varchar        as trade_date
         , to_char(to_date(so.create_date_id::varchar, 'YYYYMMDD'),
                   'DD/MM/YYYY')::varchar                                                      as order_creation_date
         , to_char(so.create_time, 'HH24:MI:SS.MS')::varchar                                   as order_creation_time
         , so.parent_client_order_id                                                           as parent_order_id
         , so.client_order_id                                                                  as order_id
         , so.ex_destination
         , so.instrument_id
         , so.instrument_type_id
         , so.sub_strategy_id
         , so.sub_strategy_desc
         , so.strtg_decision_reason_code
         , so.exchange_id
         , so.side
         , so.open_close
         , so.order_qty
         , so.price
         , so.stop_price
         , so.order_type_id
         , so.exec_instruction
         , so.multileg_reporting_type
         , so.time_in_force_id
         , so.account_id
         , so.trading_firm_id
         , ss.order_status
         , to_char(ss.exec_time, 'DD/MM/YYYY')::varchar                                        as action_date
         , to_char(ss.exec_time, 'HH24:MI:SS.MS')::varchar                                     as action_time
         , ss.exch_exec_id                                                                     as action_id
         --,  ss.exec_id  as  action_id
         , ss.is_busted
         , case when ss.order_status = '4' then so.order_qty - ss.cum_qty else ss.last_qty end as action_qty
         , ss.last_px                                                                          as execution_price
         , ss.mic_code                                                                         as mic_code
         , (case
                when em.exchange_to is not null --  use  mapping  if  it  exists
                    then coalesce(de_em.mic_code, em.exchange_to)
                when de.mic_code is not null --  use  mic_code  of  exchange  if  last_mkt  is  equal  to  exchange_id  or  exchange  mic_code
                    then de.mic_code
                when dlm.last_mkt is not null --  use  last_mkt  of  exchange  to  find  mic_code.  in  case  mic  code  is  empty  -  use  last_mkt
                    then coalesce(de_dlm.mic_code, dlm.last_mkt)
                when de_activ.mic_code is not null --  use  activ_exchange_code  of  exchange  for  last_mkt  value  to  find  mic_code
                    then de_activ.mic_code
                else ss.last_mkt
        end)::varchar                                                                          as last_mkt_mic
         , e.real_exchange_id
         , ss.trade_liquidity_indicator
         , so.client_id_text
         , 'N'::varchar                                                                        as further_routable_flag
         , 'N'::varchar                                                                        as ioi_flag
         , (case
                when ss.order_status = '5' then to_char(ss.exec_time, 'YYYY-MM-DD  HH24:MI:SS.MS')
                else null end)::varchar                                                        as order_modified_ts
         , ss.payment_for_order_flow_received::varchar
         , ss.payment_for_profit_sharing_received::varchar
         , ss.rebate_received_for_order_execution::varchar
         , ss.fee_paid_for_order_execution::varchar
         , ss.net_fee_rebate::varchar
         , ss.net_amount_paid_received::varchar
         , ss.net_rate_per_share::varchar --  just  to  export  3  months
          , 'N'                                                                                 as is_parent
         , so.cmta
         , ss.ftr_cmta
         , so.opt_exec_broker_id
         , so.fx_ex_destination
         , so.target_location_id
    from tmp_606_jpm_str_ord so
             left join tmp_606_jpm_str_status ss
                       ON so.order_id = ss.order_id
             left join dwh.d_exchange e
                       ON so.exchange_id = e.exchange_id and e.is_active = true
             left join staging.away_exchange_mapping em
                       on ss.exchange_id = em.exchange_from and ss.last_mkt = em.exchange_code
             left join lateral
        (
        select de.exchange_id, de.mic_code
        from dwh.d_exchange de
        where 1 = 1
          and de.exchange_id = em.exchange_to
          and de.mic_code is not null
          and de.is_active
        limit 1
        ) de_em on true
             left join dwh.d_last_market dlm
                       on ss.last_mkt = dlm.last_mkt
             left join lateral
        (
        select de.exchange_id, de.mic_code
        from dwh.d_exchange de
        where 1 = 1
          and de.last_mkt = dlm.last_mkt
          and de.mic_code is not null
          and de.is_active
        limit 1
        ) de_dlm on true
             left join lateral
        (
        select de.exchange_id, de.mic_code
        from dwh.d_exchange de
        where 1 = 1
          and de.activ_exchange_code = ss.last_mkt
          and de.mic_code is not null
          and de.is_active
        limit 1
        ) de_activ on true
             left join lateral
        (
        select de.exchange_id, de.mic_code
        from dwh.d_exchange de
        where 1 = 1
          and (de.mic_code = ss.last_mkt or de.exchange_id = ss.last_mkt)
          and de.mic_code is not null
          and de.is_active
        limit 1
        ) de on true
    where coalesce(ss.order_status, '-1') <> '8';
    GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
    raise NOTICE 'l_row_cnt  =  %  ', l_row_cnt;

    execute 'analyze  tmp_606_jpm_src';

    select public.load_log(l_load_id, l_step_id, 'Inserted  into  tmp_606_jpm_src  ', l_row_cnt, 'I')
    into l_step_id;

    --execute  'DROP  TABLE  IF  EXISTS  trash.sdn_tmp_606_jpm_src;';
    --create  table  trash.sdn_tmp_606_jpm_src  as  select  *  from  tmp_606_jpm_src;


    RETURN QUERY
        select 'Trade  Date,Order  Creation  Date,Order  Creation  Time,Parent  Order_ID,Order  ID,Directed  Venue,Execution  Strategy  Name,Destination  ID,Side,Order  Size,Stop  Price,Limit  Price,Trading  Currency,Order  Type,Special  Handling  Instructions,Pegged  Status,Time  in  Force,Capacity,Recv_Method,Trader,Reporting  Entity,Client  Account,Client  Name,Order  Status,Action  Date,Action  Time,Action  ID,Action  Size,Execution  Price,Execution  Status,Last  Market,Last  Liquidity,OMS  provider,ISIN,Cusip,Ticker  Symbol,Options  Symbol,Strike  Price(Options),Expiration  Date(Options),Held  Status,Settlement  Type,Payment  for  Order  Flow  Received,Payment  for  Profit  Sharing  Received,Rebate  received  for  Order  execution,Fee  paid  for  Order  execution,Net  Fee/Rebate,Net  Amount  Paid/Received,Net  Rate(Per  Share),Further  Routable  Flag,IOI  Flag,Order  Modified  Timestamp,CMTA,Exec  Broker'::text as row_header
        union all
        select coalesce(s.trade_date::varchar, '') || ',' || --  as  "Trade  Date"
               coalesce(s.order_creation_date::varchar, '') || ',' || --  as  "Order  Creation  Date"
               coalesce(s.order_creation_time::varchar, '') || ',' || --  as  "Order  Creation  Time"
               coalesce(s.parent_order_id::varchar, '') || ',' || --  as  "Parent  Order_ID"
               coalesce(s.order_id::varchar, '') || ',' || --  as  "Order  ID"
               coalesce(s.directed_venue::varchar, '') || ',' || --  as  "Directed  Venue"
               coalesce(s.execution_strategy_name::varchar, '') || ',' || --  as  "Execution  Strategy  Name"
               coalesce(s.destination_id::varchar, '') || ',' || --  as  "Destination  ID"
               coalesce(s.side::varchar, '') || ',' || --  as  "Side"
               coalesce(s.order_size::varchar, '') || ',' || --  as  "Order  Size"
               coalesce(s.stop_price::varchar, '') || ',' || --  as  "Stop  Price"
               coalesce(s.limit_price::varchar, '') || ',' || --  as  "Limit  Price"
               coalesce(s.trading_currency::varchar, '') || ',' || --  as  "Trading  Currency"
               coalesce(s.order_type::varchar, '') || ',' || --  as  "Order  Type"
               coalesce(s.special_handling_instructions::varchar, '') ||
               ',' || --  as  "Special  Handling  Instructions"
               coalesce(s.pegged_status::varchar, '') || ',' || --  as  "Pegged  Status"
               coalesce(s.time_in_force::varchar, '') || ',' || --  as  "Time  in  Force"
               coalesce(s.capacity::varchar, '') || ',' || --  as  "Capacity"
               coalesce(s.recv_method::varchar, '') || ',' || --  as  "Recv_Method"
               coalesce(s.trader::varchar, '') || ',' || --  as  "Trader"
               coalesce(s.reporting_entity::varchar, '') || ',' || --  as  "Reporting  Entity"
               coalesce(s.client_account::varchar, '') || ',' || --  as  "Client  Account"
               coalesce(s.client_name::varchar, '') || ',' || --  as  "Client  Name"
               coalesce(s.order_status::varchar, '') || ',' || --  as  "Order  Status"
               coalesce(s.action_date::varchar, '') || ',' || --  as  "Action  Date"
               coalesce(s.action_time::varchar, '') || ',' || --  as  "Action  Time"
               coalesce(s.action_id::varchar, '') || ',' || --  as  "Action  ID"
               coalesce(s.action_size::varchar, '') || ',' || --  as  "Action  Size"
               coalesce(s.execution_price::varchar, '') || ',' || --  as  "Execution  Price"
               coalesce(s.execution_status::varchar, '') || ',' || --  as  "Execution  Status"
               coalesce(s.last_market::varchar, '') || ',' || --  as  "Last  Market"
               coalesce(s.last_liquidity::varchar, '') || ',' || --  as  "Last  Liquidity"
               coalesce(s.oms_provider::varchar, '') || ',' || --  as  "OMS  provider"
               coalesce(s.isin::varchar, '') || ',' || --  as  "ISIN"
               coalesce(s.cusip::varchar, '') || ',' || --  as  "Cusip"
               coalesce(s.ticker_symbol::varchar, '') || ',' || --  as  "Ticker  Symbol"
               coalesce(s.options_symbol::varchar, '') || ',' || --  as  "Options  Symbol"
               coalesce(s.strike_price::varchar, '') || ',' || --  as  "Strike  Price(Options)"
               coalesce(s.expiration_date::varchar, '') || ',' || --  as  "Expiration  Date(Options)"
               coalesce(s.held_status::varchar, '') || ',' || --  as  "Held  Status"
               coalesce(s.settlement_type::varchar, '') || ',' || --  as  "Settlement  Type"
               coalesce(s.payment_for_order_flow_received::varchar, '') ||
               ',' || --  as  "Payment  for  Order  Flow  Received"
               coalesce(s.payment_for_profit_sharing_received::varchar, '') ||
               ',' || --  as  "Payment  for  Profit  Sharing  Received"
               coalesce(s.rebate_received_for_order_execution::varchar, '') ||
               ',' || --  as  "Rebate  received  for  Order  execution"
               coalesce(s.fee_paid_for_order_execution::varchar, '') ||
               ',' || --  as  "Fee  paid  for  Order  execution"
               coalesce(s.net_fee_rebate::varchar, '') || ',' || --  as  "Net  Fee/Rebate"
               coalesce(s.net_amount_paid_received::varchar, '') || ',' || --  as  "Net  Amount  Paid/Received"
               coalesce(s.net_rate_per_share::varchar, '') || ',' || --  as  "Net  Rate(Per  Share)"
               coalesce(s.further_routable_flag::varchar, '') || ',' || --  as  "Further  Routable  Flag"
               coalesce(s.ioi_flag::varchar, '') || ',' || --  as  "IOI  Flag"
               coalesce(s.order_modified_timestamp::varchar, '') || ',' || --  as  "Order  Modified  Timestamp"
               coalesce(s.cmta::varchar, '') || ',' || --  as  "CMTA"
               coalesce(s.exec_broker::varchar, '') --  as  "Exec  Broker"

                   as roe
        from (
                 --  will  be  CSV  format,  so  all  fialds  are  of  text  datatype
                 select src.trade_date
                      , src.order_creation_date
                      , src.order_creation_time
                      , src.parent_order_id
                      , src.order_id
                      --,  coalesce(ed.real_exchange_id,  src.ex_destination)::varchar  as  directed_venue
                      , case
                            when src.fx_ex_destination = 'BRKPT'::varchar
                                then src.target_location_id
                            else coalesce(ed.real_exchange_id, src.ex_destination)::varchar
                     end                                                                     as directed_venue
                      --,  ts.target_strategy_name  as  execution_strategy_name  ---  ???
                      , case
                            when src.fx_ex_destination = 'BRKPT'::varchar
                                then null
                            else ts.target_strategy_name
                     end                                                                     as execution_strategy_name
                      , src.sub_strategy_desc
                      --,  src.sub_strategy_id,  src.strtg_decision_reason_code  ---  ???
                      --,  sdrc.strategy_user_data  ---  ???
                      , coalesce(e.real_exchange_id, src.exchange_id)                        as destination_id
                      , (case
                             when src.instrument_type_id = 'E'
                                 then
                                 case
                                     when src.side = '1' then 'B' --  B  =  Buy
                                     when src.side = '2' then 'S' --  S  =  Sell
                                     when src.side = '?' then 'Q' --  Q  =  Buy  cover
                                     when src.side = '5' then 'P' --  P  =  Sell  Short
                                     when src.side = '6' then 'E' --  E  =  Sell  Short  Exempt
                                     when src.side = '3' then 'M' --  M  =  Buy  minus
                                     when src.side = '4' then 'L' --  L  =  Sell  Plus
                                     end
                             else
                                 case
                                     when src.side = '1' and src.open_close = 'O' and oc.put_call = '1'
                                         then 'C' --  C  =  Buy  Call  Open
                                     when src.side = '1' and src.open_close = 'C' and oc.put_call = '1'
                                         then 'D' --  D  =  Buy  Call  Closed
                                     when src.side = '1' and src.open_close = 'O' and oc.put_call = '0'
                                         then 'F' --  F  =  Buy  Put  Open
                                     when src.side = '1' and src.open_close = 'C' and oc.put_call = '0'
                                         then 'G' --  G  =  Buy  Put  Closed
                                     when src.side = '2' and src.open_close = 'O' and oc.put_call = '1'
                                         then 'H' --  H  =  Sell  Call  Open
                                     when src.side = '2' and src.open_close = 'C' and oc.put_call = '1'
                                         then 'J' --  J  =  Sell  Call  Closed
                                     when src.side = '2' and src.open_close = 'O' and oc.put_call = '0'
                                         then 'I' --  I  =  Sell  Put  Open
                                     when src.side = '2' and src.open_close = 'C' and oc.put_call = '0'
                                         then 'K' --  K  =  Sell  Put  Closed
                                     end
                     end)::varchar                                                           as side
                      --  ,  src.side  as  src_side
                      --  ,  src.open_close
                      --  ,  oc.put_call
                      --  ,  i.display_instrument_id
                      --  ,  src.instrument_type_id
                      , src.order_qty                                                        as order_size
                      , src.stop_price                                                       as stop_price
                      , src.price                                                            as limit_price
                      , 'USD'::varchar                                                       as trading_currency --  hardcode
                      , (case
                             when ot.order_type_short_name = 'MKT' then 'MKT' --  MKT  =  Market  Order
                             when ot.order_type_short_name = 'MOC' then 'MOC' --  MOC  =  Market  on  Close
                             when ot.order_type_short_name = 'LMT' then 'LMT' --  LMT  =  Limit  Order
                             when ot.order_type_short_name = 'LOC' then 'LOC' --  LOC  =  Limit  on  Close
                             when ot.order_type_short_name in ('MOO', 'LOO')
                                 then 'OPG' --  OPG  =  Market/Limit  Opening  Order
                             when ot.order_type_short_name = 'STL' then 'SLM' --  SLM  =  Stop  Limit
                             when ot.order_type_short_name = '?' then 'SLQ' --  SLQ  =  Stop  Limit  Quote
                             when ot.order_type_short_name = '?' then 'SOQ' --  SOQ  =  Stop  On  Quote
                             when ot.order_type_short_name = 'STP' then 'STP' --  STP  =  Stop  Order
                             else ot.order_type_short_name
                     end)::varchar                                                           as order_type
                      --,  src.order_type_id
                      , (case --  tag  18?
                             when src.exec_instruction = 'f' then 'ISO' --  ISO  =  Intermarket  Sweep  Order
                             when src.exec_instruction = '?' then 'RSV' --  RSV  =  Reserve  Order
                             when src.exec_instruction = 'G' then 'AON' --  AON  =  All  or  None
                             when src.exec_instruction = 'E' then 'DNI' --  DNI  =  Do  not  increase
                             when src.exec_instruction = 'F' then 'DNR' --  DNR  =  Do  not  reduce
                             when src.exec_instruction = 'n' then 'DNR' --'NRO'  --  short?  "Non-routable  orders"
                             when src.exec_instruction = 'h'
                                 then 'DNR' --'HNS'  --  short?  "Hide  Not  Slide  eligible"
                             when src.exec_instruction = '?' then 'OB' --  OB    =  Or  Better
                             when src.exec_instruction like '1%' then 'NH' --  Not  Held
                             when src.exec_instruction like '5%' then 'H' --  Held
                             when src.exec_instruction = '6'
                                 then 'ALO' --  PNP  in  dict.  >>  confluence:  Order  parameters  supported  by  exchanges
                             when src.exec_instruction = 'P' then 'FP'
                             when src.exec_instruction = 'R' then 'FR'
                             when src.exec_instruction = 'M' then 'FM' -->>  from  reporting.getEhubOats
                             when src.exec_instruction = 'B' then 'FB'
                             when src.exec_instruction = 'N' then 'FN' --  "No  Peg"
                             when src.exec_instruction = 'i'
                                 then 'IEX' --  description  is  absent  -------confluence:  SOR  Equities  -  Street  Order  Parameters--------!!!
                             when src.multileg_reporting_type = '2'
                                 then 'OPT' --  OPT  =  Complex  Option  Order  --  ???
                             else coalesce(xi.exec_instruction_name, src.exec_instruction)
                     end)::varchar                                                           as special_handling_instructions
                      --,  src.exec_instruction
                      --,  xi.exec_instruction_name
                      , (case
                             when src.sub_strategy_desc = 'SYNTPEG' then 'Y'
                             when src.exec_instruction in ('P', 'R', 'L', 'M', 'I', 'r', 'K', 'k', 'd') then 'Y'
                             when src.order_type_id = 'P' then 'Y'
                             else 'N'
                     end)::varchar                                                           as pegged_status
                      --  OrdType(40)  =  'P'  (Peg)
                      --and  COALESCE(o.exec_instruction,  'N')  not  in  ('L',  'M',  'O',  'P',  'R')  --  3)  exclude  Pegged  orders  via  ExecInstructions.  Peggeds  are  related  to  peculiar  Exchanges
                      --  18='L'  (less  aggressive  than  midpoint  and  1  tick  inside  NBBO)
                      --  when  CL.SUB_STRATEGY  =  'SYNTPEG'  then  'PEG'
                      , (case
                             when tif.tif_id = '1' then 'GTC' --  GTC  =  Good  Till  Cancelled
                             when tif.tif_id = '6' then 'GTD' --  GTD  =  Good  Till  Date
                             when tif.tif_id = '?' then 'GTM' --  GTM  =  Good  Till  Month
                             when tif.tif_id = '?' then 'GTT' --  GTT  =  Good  Till  Time
                             when tif.tif_id = '?' then 'GTW' --  GTW  =  Good  Till  Week
                             when tif.tif_id = '5' then 'GTX' --  GTX  =  GTC  +  Extended  Crossing  session
                             when tif.tif_id = '4' then 'FOK' --  FOK  =  Fill  or  Kill
                             when tif.tif_id = '0' then 'DAY' --  DAY  =  Day  Order
                             when tif.tif_id = '3' then 'IOC' --  IOC  =  Immediate  or  Cancel
                             when tif.tif_id = '2' then 'OPG' --  At  open
                             when tif.tif_id = '7' then 'CLO' --  At  close
                             when tif.tif_id = 'z' then 'IOC' --  IOC  AON
                             else coalesce(tif.tif_short_name, src.time_in_force_id)
                     end)::varchar                                                           as time_in_force
                      --,  src.time_in_force_id
                      , (case
                             when cpt.order_capacity_id = 'A' then 'AG'
                             when cpt.order_capacity_id = 'R' then 'RP'
                             when cpt.order_capacity_id = 'P' then 'OP'
                             else ac.eq_order_capacity
                     end)::varchar                                                           as capacity
                      , 'WEB'::varchar                                                       as recv_method      ---  hardcode
                      , src.client_id_text                                                   as trader           --  109  tag(ClientID)
                      , null::varchar                                                        as reporting_entity --  leave  blank
                      , ac.account_name                                                      as client_account
                      , tf.trading_firm_name                                                 as client_name
                      , (case
                             when src.order_status = '1' then 'L'
                             when src.order_status = '2' then 'F'
                             when src.order_status = '4' then 'C'
                             when src.order_status = '8' then 'Rj'
                             when src.order_status = '5' then 'Rp'
                             when src.order_status is null then 'O' --  parent  order  status
                     end)::varchar                                                           as order_status
                      , src.action_date                                                      as action_date
                      , src.action_time                                                      as action_time
                      , src.action_id                                                        as action_id
                      , src.action_qty                                                       as action_size
                      , nullif(src.execution_price, 0.0)                                     as execution_price
                      , (case when src.is_busted = 'Y' then 'B' end)::varchar                as execution_status
                      --,  src.mic_code  as  last_market
                      , coalesce(src.last_mkt_mic, src.mic_code)                             as last_market
                      , li.liquidity_indicator_type_id::varchar                              as last_liquidity   --  added,  removed  liquidity,  ...
                      --,  src.exchange_id
                      --,  src.real_exchange_id
                      --,  src.trade_liquidity_indicator
                      , null::varchar                                                        as oms_provider     --  leave  blank
                      , null::varchar                                                        as isin             --  leave  blank
                      , null::varchar                                                        as cusip            --  leave  blank
                      , i.symbol                                                             as ticker_symbol
                      , oc.opra_symbol                                                       as options_symbol
                      , oc.strike_price                                                      as strike_price
                      --,  to_char(i.last_trade_date,  'YYYY-MM-DD')::varchar  as  expiration_date
                      , to_char(i.last_trade_date, 'DD/MM/YYYY')::varchar                    as expiration_date
                      , (case
                             when src.exec_instruction like '1%' then 'NH' --  Not  Held
                             when src.exec_instruction like '5%' then 'H' --  Held
--                            else  'NH'
                     end)::varchar                                                           as held_status
                      , null::varchar                                                        as settlement_type  --  leave  blank
                      --  economics
                      , coalesce(src.payment_for_order_flow_received, '0.0000'::varchar)     as payment_for_order_flow_received
                      , coalesce(src.payment_for_profit_sharing_received, '0.0000'::varchar) as payment_for_profit_sharing_received
                      , coalesce(src.rebate_received_for_order_execution, '0.0000'::varchar) as rebate_received_for_order_execution
                      , coalesce(src.fee_paid_for_order_execution, '0.0000'::varchar)        as fee_paid_for_order_execution
                      , coalesce(src.net_fee_rebate, '0.0000'::varchar)                      as net_fee_rebate
                      , coalesce(src.net_amount_paid_received, '0.0000'::varchar)            as net_amount_paid_received
                      , coalesce(src.net_rate_per_share, '0.0000'::varchar)                  as net_rate_per_share
                      --
                      , src.further_routable_flag                                            as further_routable_flag
                      , src.ioi_flag                                                         as ioi_flag
                      , src.order_modified_ts                                                as order_modified_timestamp
                      , (case
                             when src.trading_firm_id in ('jpmjisu')
                                 then '' --coalesce(src.cmta,  src.ftr_cmta,  '352')
                             when src.trading_firm_id in ('jpmemm')
                                 then coalesce(src.cmta, src.ftr_cmta)
                             else coalesce(src.cmta, src.ftr_cmta)
                     end)                                                                    as cmta
                      --,  eb.opt_exec_broker  as  exec_broker
                      , (case
                             when src.trading_firm_id in ('jpmjisu')
                                 then '352' --'333'
                             when src.trading_firm_id in ('jpmemm')
                                 then '352'
                             when src.trading_firm_id in ('jpmgw01')
                                 then '352'
                             else eb.opt_exec_broker
                     end)                                                                    as exec_broker
                 from (select *
                       from tmp_606_jpm_src) src ---  !!!
                 --  lookups  !!!
                          left join
                      (select ed.ex_destination_code
                            , ed.instrument_type_id
                            , max(ex.real_exchange_id) as real_exchange_id
                       from dwh.d_ex_destination ed
                                join dwh.d_exchange ex
                                     on ed.exchange_id = ex.exchange_id
                       where ed.is_active = true
                         and ex.is_active = true
                       group by ed.ex_destination_code
                              , ed.instrument_type_id
                       order by 1, 2) ed
                      ON src.ex_destination = ed.ex_destination_code
                          and src.instrument_type_id = ed.instrument_type_id
                          left join dwh.d_exchange e
                                    ON src.exchange_id = e.exchange_id and e.is_active = true
                          left join dwh.d_target_strategy ts
                                    ON src.sub_strategy_id = ts.target_strategy_id
                          left join dwh.d_strategy_decision_reason_code sdrc
                                    ON src.strtg_decision_reason_code = sdrc.strategy_decision_reason_code
                          left join dwh.d_instrument i
                                    ON src.instrument_id = i.instrument_id
                          left join dwh.d_option_contract oc
                                    ON i.instrument_id = oc.instrument_id
                          left join dwh.d_order_type ot
                                    ON src.order_type_id = ot.order_type_id
                          left join staging.exec_instruction xi
                                    ON src.exec_instruction = xi.exec_instruction_id
                          left join dwh.d_time_in_force tif
                                    ON src.time_in_force_id = tif.tif_id
                          left join dwh.d_account ac
                                    ON src.account_id = ac.account_id
                          left join dwh.d_order_capacity cpt
                                    ON ac.eq_order_capacity = cpt.order_capacity_id
                          left join dwh.d_trading_firm tf
                                    ON ac.trading_firm_unq_id = tf.trading_firm_unq_id
                          left join dwh.d_liquidity_indicator li
                                    ON src.real_exchange_id = li.exchange_id and
                                       src.trade_liquidity_indicator = li.trade_liquidity_indicator and
                                       li.is_active = true
                          left join dwh.d_opt_exec_broker eb
                                    on src.opt_exec_broker_id = eb.opt_exec_broker_id
                 order by src.trade_date, src.order_creation_date, src.parent_order_id, src.order_creation_time,
                          src.order_id, src.action_time, src.action_id) s;

    select public.load_log(l_load_id, l_step_id, 'dash360.report_ihs_markit_606a_jpm_execution_report  FINISHED===',
                           coalesce(l_row_cnt, 0), 'O')
    into l_step_id;

end;
$function$
;

EXPLAIN
SELECT f.order_id,
       so.client_order_id
FROM tmp_606_jpm_fyc_both_ord f
JOIN LATERAL (
    SELECT so.client_order_id
    FROM dwh.client_order so
    WHERE so.order_id = f.order_id
      AND so.parent_order_id IS NOT NULL
      AND so.create_date_id BETWEEN :l_start_date_id
                                AND :l_end_date_id
      AND so.trans_type <> 'F'
      AND so.multileg_reporting_type IN ('1', '2')
    LIMIT 1
) so ON TRUE
WHERE f.is_parent = 0;


EXPLAIN
SELECT f.order_id,
       so.client_order_id
FROM tmp_606_jpm_fyc_both_ord f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN :l_start_date_id
                             AND :l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2')
WHERE f.is_parent = 0;


SET enable_nestloop = off;

EXPLAIN
SELECT f.order_id,
       so.client_order_id
FROM tmp_606_jpm_fyc_both_ord f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN :l_start_date_id
                             AND :l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2')
WHERE f.is_parent = 0;

RESET enable_nestloop;

SELECT reltuples::bigint AS estimated_rows,
       relpages,
       pg_size_pretty(pg_relation_size(oid)) AS table_size,
       pg_size_pretty(pg_indexes_size(oid)) AS indexes_size
FROM pg_class
WHERE relname = 'client_order_202611';


SELECT name, setting, unit
FROM pg_settings
WHERE name IN (
    'work_mem',
    'hash_mem_multiplier',
    'random_page_cost',
    'seq_page_cost',
    'effective_cache_size',
    'shared_buffers',
    'max_parallel_workers_per_gather'
)
ORDER BY name;


EXPLAIN
SELECT f.order_id,
       so.client_order_id
FROM (
    SELECT order_id
    FROM tmp_606_jpm_fyc_both_ord
    WHERE is_parent = 0
    ORDER BY order_id
    OFFSET 0
) f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN :l_start_date_id
                             AND :l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2');

SELECT schemaname,
       tablename,
       attname,
       n_distinct,
       correlation
FROM pg_stats
WHERE tablename IN (
    'tmp_606_jpm_fyc_both_ord',
    'client_order_202611'
)
AND attname = 'order_id';

CREATE TEMP TABLE tmp_606_test_order_ids AS
SELECT order_id
FROM tmp_606_jpm_fyc_both_ord
WHERE is_parent = 0
LIMIT 1000000;

ANALYZE tmp_606_test_order_ids;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT f.order_id,
       so.client_order_id
FROM tmp_606_test_order_ids f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN :l_start_date_id
                             AND :l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2');


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT f.order_id,
       so.client_order_id
FROM (
    SELECT order_id
    FROM tmp_606_test_order_ids
    ORDER BY order_id
    OFFSET 0
) f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN :l_start_date_id
                             AND :l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2');


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT f.order_id,
       so.client_order_id
FROM (
    SELECT order_id
    FROM tmp_606_test_order_ids
    ORDER BY order_id DESC
    OFFSET 0
) f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN :l_start_date_id
                             AND :l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2');


CREATE TEMP TABLE tmp_606_test_orders AS
SELECT order_id,
       parent_order_id
FROM tmp_606_jpm_fyc_both_ord
WHERE is_parent = 0
LIMIT 1000000;

ANALYZE tmp_606_test_orders;

SELECT count(*) AS cnt,
       count(DISTINCT parent_order_id) AS cnt_parent
FROM tmp_606_test_orders;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT f.order_id,
       po.client_order_id
FROM tmp_606_test_orders f
JOIN LATERAL (
    SELECT po.client_order_id
    FROM dwh.client_order po
    WHERE po.order_id = f.parent_order_id
      AND po.create_date_id BETWEEN :l_gtc_start_date_id
                                AND :l_end_date_id
    LIMIT 1
) po ON TRUE;


CREATE TEMP TABLE tmp_606_test_fix_ids AS
SELECT f.order_id,
       so.fix_message_id
FROM tmp_606_test_orders f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN :l_start_date_id
                             AND :l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2');

ANALYZE tmp_606_test_fix_ids;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT f.order_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM tmp_606_test_fix_ids f
LEFT JOIN LATERAL (
    SELECT j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fix_capture.fix_message_json j
    WHERE j.date_id BETWEEN :l_start_date_id
                        AND :l_end_date_id
      AND j.fix_message_id = f.fix_message_id
    LIMIT 1
) fx ON TRUE;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT f.order_id,
       COALESCE(
           po_current.client_order_id,
           po_history.client_order_id
       ) AS client_order_id

FROM tmp_606_test_orders f

LEFT JOIN LATERAL (
    SELECT po.client_order_id,
           TRUE AS found
    FROM dwh.client_order po
    WHERE po.order_id = f.parent_order_id
      AND po.create_date_id BETWEEN :l_start_date_id
                                AND :l_end_date_id
    LIMIT 1
) po_current ON TRUE

LEFT JOIN LATERAL (
    SELECT po.client_order_id,
           TRUE AS found
    FROM dwh.client_order po
    WHERE po_current.found IS NULL
      AND po.order_id = f.parent_order_id
      AND po.create_date_id >= :l_gtc_start_date_id
      AND po.create_date_id < :l_start_date_id
    LIMIT 1
) po_history ON TRUE

WHERE po_current.found IS TRUE
   OR po_history.found IS TRUE;


CREATE TEMP TABLE tmp_606_test_fix_ids_v2 AS
SELECT f.order_id,
       so.fix_message_id,
       so.create_date_id
FROM tmp_606_test_orders f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN :l_start_date_id
                             AND :l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2');

ANALYZE tmp_606_test_fix_ids_v2;


SELECT count(*) AS cnt_total,

       count(*) FILTER (
           WHERE fx.date_id = f.create_date_id
       ) AS cnt_same_date,

       count(*) FILTER (
           WHERE fx.date_id <> f.create_date_id
       ) AS cnt_different_date,

       count(*) FILTER (
           WHERE fx.date_id IS NULL
       ) AS cnt_not_found

FROM tmp_606_test_fix_ids_v2 f

LEFT JOIN LATERAL (
    SELECT j.date_id
    FROM fix_capture.fix_message_json j
    WHERE j.date_id BETWEEN :l_start_date_id
                        AND :l_end_date_id
      AND j.fix_message_id = f.fix_message_id
    LIMIT 1
) fx ON TRUE;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT f.order_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM tmp_606_test_fix_ids_v2 f

LEFT JOIN LATERAL (
    SELECT j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fix_capture.fix_message_json j
    WHERE j.fix_message_id = f.fix_message_id
      AND j.date_id = f.create_date_id
      AND j.date_id BETWEEN :l_start_date_id
                        AND :l_end_date_id
    LIMIT 1
) fx ON TRUE;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT f.order_id,
       j.fix_message ->> '439' AS so_cmta,
       j.fix_message ->> '100' AS so_ex_dest,
       j.fix_message ->> '143' AS so_target_location_id
FROM tmp_606_test_fix_ids_v2 f

LEFT JOIN fix_capture.fix_message_json j
    ON j.fix_message_id = f.fix_message_id
   AND j.date_id = f.create_date_id
   AND j.date_id BETWEEN :l_start_date_id
                     AND :l_end_date_id;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT f.order_id,
       po.client_order_id
FROM tmp_606_test_orders f

JOIN LATERAL (
    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = f.parent_order_id
          AND po.create_date_id BETWEEN :l_start_date_id
                                    AND :l_end_date_id
        LIMIT 1
    )

    UNION ALL

    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = f.parent_order_id
          AND po.create_date_id >= :l_gtc_start_date_id
          AND po.create_date_id < :l_start_date_id
        LIMIT 1
    )

    LIMIT 1
) po ON TRUE;


CREATE TEMP TABLE tmp_606_test_parent_v2 AS
SELECT order_id,
       order_routed_date_id
FROM tmp_606_jpm_fyc_both_ord
WHERE is_parent = 1
LIMIT 100000;

ANALYZE tmp_606_test_parent_v2;


CREATE TEMP TABLE tmp_606_test_parent_data AS
SELECT f.order_id,
       f.order_routed_date_id,
       po.create_date_id,
       po.fix_message_id
FROM tmp_606_test_parent_v2 f

JOIN LATERAL (
    (
        SELECT po.create_date_id,
               po.fix_message_id
        FROM dwh.client_order po
        WHERE po.order_id = f.order_id
          AND po.parent_order_id IS NULL
          AND po.create_date_id BETWEEN :l_start_date_id
                                    AND :l_end_date_id
          AND po.create_date_id >= :l_gtc_start_date_id
          AND po.trans_type <> 'F'
          AND po.multileg_reporting_type IN ('1', '2')
        LIMIT 1
    )

    UNION ALL

    (
        SELECT po.create_date_id,
               po.fix_message_id
        FROM dwh.client_order po
        WHERE po.order_id = f.order_id
          AND po.parent_order_id IS NULL
          AND po.create_date_id >= :l_gtc_start_date_id
          AND po.create_date_id < :l_start_date_id
          AND po.create_date_id <= :l_end_date_id
          AND po.trans_type <> 'F'
          AND po.multileg_reporting_type IN ('1', '2')
        LIMIT 1
    )

    LIMIT 1
) po ON TRUE;

ANALYZE tmp_606_test_parent_data;


SELECT count(*) AS cnt_total,

       count(DISTINCT order_id) AS cnt_orders,

       count(DISTINCT fix_message_id) AS cnt_fix_messages,

       count(*) FILTER (
           WHERE create_date_id >= :l_start_date_id
       ) AS cnt_current_period,

       count(*) FILTER (
           WHERE create_date_id < :l_start_date_id
       ) AS cnt_historical,

       count(*) FILTER (
           WHERE order_routed_date_id = create_date_id
       ) AS cnt_same_date,

       count(*) FILTER (
           WHERE order_routed_date_id < create_date_id
       ) AS cnt_routed_before_create,

       count(*) FILTER (
           WHERE order_routed_date_id > create_date_id
       ) AS cnt_routed_after_create,

       count(*) FILTER (
           WHERE order_routed_date_id IS NULL
       ) AS cnt_null_routed_date

FROM tmp_606_test_parent_data;


SELECT count(*) AS cnt_total,

       count(*) FILTER (
           WHERE fx.date_id = f.create_date_id
       ) AS cnt_fix_eq_create,

       count(*) FILTER (
           WHERE fx.date_id = f.order_routed_date_id
       ) AS cnt_fix_eq_routed,

       count(*) FILTER (
           WHERE fx.date_id = f.create_date_id
             AND fx.date_id = f.order_routed_date_id
       ) AS cnt_fix_eq_both,

       count(*) FILTER (
           WHERE fx.date_id > f.order_routed_date_id
             AND fx.date_id < f.create_date_id
       ) AS cnt_fix_between,

       count(*) FILTER (
           WHERE fx.date_id IS NULL
       ) AS cnt_not_found

FROM (
    SELECT *
    FROM tmp_606_test_parent_data
    LIMIT 10000
) f

LEFT JOIN LATERAL (
    SELECT j.date_id
    FROM fix_capture.fix_message_json j
    WHERE j.fix_message_id = f.fix_message_id
      AND j.date_id BETWEEN f.order_routed_date_id
                        AND f.create_date_id
      AND j.date_id BETWEEN :l_gtc_start_date_id
                        AND :l_end_date_id
    LIMIT 1
) fx ON TRUE;




SELECT schemaname,
       relname,
       n_live_tup,
       n_dead_tup,
       n_mod_since_analyze,
       last_analyze,
       last_autoanalyze
FROM pg_stat_all_tables
WHERE relname IN (
    'flat_trade_record',
    'flat_trade_record_202611',
    'ihs_markit_606_economic_fields',
    'ihs_markit_606_economic_fields_202611'
)
ORDER BY relname;


CREATE TEMP TABLE tmp_606_test_str_status AS
SELECT order_id,
       status_date_id,
       parent_order_id,
       client_order_id
FROM tmp_606_jpm_str_ord
LIMIT 100000;

ANALYZE tmp_606_test_str_status;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT s.order_id,
       ex.exec_id,
       ex.exch_exec_id,
       ex.exec_date_id
FROM tmp_606_test_str_status s

JOIN LATERAL (
    SELECT ex.exec_id,
           ex.exch_exec_id,
           ex.exec_date_id
    FROM dwh.execution ex
    WHERE ex.order_id = s.order_id
      AND ex.exec_date_id = s.status_date_id
      AND ex.exec_date_id BETWEEN :l_start_date_id
                              AND :l_end_date_id
      AND (
             ex.order_status IN ('1', '2', '4', '5', '8')
          OR ex.exec_type IN ('F', 'G')
      )
      AND ex.exec_type <> 'y'
      AND ex.is_parent_level = FALSE
    LIMIT 900000
) ex ON TRUE;


EXPLAIN
SELECT s.order_id,
       ex.exec_id,
       ex.exch_exec_id,
       ex.exec_date_id
FROM tmp_606_test_str_status s

JOIN dwh.execution ex
    ON ex.order_id = s.order_id
   AND ex.exec_date_id = s.status_date_id
   AND ex.exec_date_id BETWEEN :l_start_date_id
                           AND :l_end_date_id
   AND (
          ex.order_status IN ('1', '2', '4', '5', '8')
       OR ex.exec_type IN ('F', 'G')
   )
   AND ex.exec_type <> 'y'
   AND ex.is_parent_level = FALSE;


SELECT schemaname,
       tablename,
       attname,
       inherited,
       n_distinct,
       null_frac
FROM pg_stats
WHERE tablename IN (
    'flat_trade_record',
    'flat_trade_record_202611',
    'ihs_markit_606_economic_fields',
    'ihs_markit_606_economic_fields_202611'
)
AND attname IN (
    'trade_record_id',
    'order_id',
    'secondary_order_id',
    'secondary_exch_exec_id',
    'date_id'
)
ORDER BY tablename, attname, inherited;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT s.order_id,
       ex.exec_id,
       ex.exch_exec_id,
       ex.exec_date_id
FROM tmp_606_test_str_status s

JOIN dwh.execution ex
    ON ex.order_id = s.order_id
   AND ex.exec_date_id = s.status_date_id
   AND ex.exec_date_id BETWEEN :l_start_date_id
                           AND :l_end_date_id
   AND (
          ex.order_status IN ('1', '2', '4', '5', '8')
       OR ex.exec_type IN ('F', 'G')
   )
   AND ex.exec_type <> 'y'
   AND ex.is_parent_level = FALSE;

CREATE TEMP TABLE tmp_606_test_exec AS
SELECT s.order_id,
       s.parent_order_id,
       s.client_order_id,
       ex.exec_date_id,
       ex.exec_id,
       ex.exch_exec_id,
       ex.exec_type,
       ex.order_status
FROM tmp_606_test_str_status s
JOIN LATERAL (
    SELECT ex.exec_date_id,
           ex.exec_id,
           ex.exch_exec_id,
           ex.exec_type,
           ex.order_status
    FROM dwh.execution ex
    WHERE ex.order_id = s.order_id
      AND ex.exec_date_id = s.status_date_id
      AND ex.exec_date_id BETWEEN :l_start_date_id
                              AND :l_end_date_id
      AND (
             ex.order_status IN ('1', '2', '4', '5', '8')
          OR ex.exec_type IN ('F', 'G')
      )
      AND ex.exec_type <> 'y'
      AND ex.is_parent_level = FALSE
    LIMIT 900000
) ex ON TRUE;

ANALYZE tmp_606_test_exec;

SELECT count(*) AS cnt_total,

       count(*) FILTER (
           WHERE exch_exec_id IS NULL
       ) AS cnt_null_exch_exec_id,

       count(*) FILTER (
           WHERE exec_type IN ('F', 'G')
       ) AS cnt_fg,

       count(DISTINCT (
           exec_date_id,
           parent_order_id,
           client_order_id,
           exch_exec_id
       )) AS cnt_distinct_trade_keys

FROM tmp_606_test_exec;


SELECT count(*) AS cnt_total,

       count(*) FILTER (
           WHERE exch_exec_id IS NULL
       ) AS cnt_null_exch_exec_id,

       count(*) FILTER (
           WHERE exec_type IN ('F', 'G')
       ) AS cnt_fg,

       count(DISTINCT (
           exec_date_id,
           parent_order_id,
           client_order_id,
           exch_exec_id
       )) AS cnt_distinct_trade_keys

FROM tmp_606_test_exec;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT s.exec_id,
       tr.*

FROM tmp_606_test_exec s

LEFT JOIN LATERAL (
    SELECT MIN(tr.is_busted) AS is_busted,
           MAX(tr.cmta) AS cmta,
           MAX(tr.exec_broker) AS exec_broker,
           MAX(tr.exch_exec_id) AS exch_exec_id,
           MAX(tr.trade_record_id) AS trade_record_id,

           SUM(ec.payment_for_order_flow_received)
               AS payment_for_order_flow_received,

           SUM(ec.payment_for_profit_sharing_received)
               AS payment_for_profit_sharing_received,

           SUM(ec.rebate_received_for_order_execution)
               AS rebate_received_for_order_execution,

           SUM(ec.fee_paid_for_order_execution)
               AS fee_paid_for_order_execution,

           SUM(ec.net_fee_rebate)
               AS net_fee_rebate,

           SUM(ec.net_amount_paid_received)
               AS net_amount_paid_received,

           AVG(ec.net_rate_per_share)
               AS net_rate_per_share

    FROM dwh.flat_trade_record tr

    LEFT JOIN eod_reports.ihs_markit_606_economic_fields ec
        ON ec.trade_record_id = tr.trade_record_id
       AND ec.date_id BETWEEN :l_start_date_id
                          AND :l_end_date_id

    WHERE tr.date_id BETWEEN :l_start_date_id
                         AND :l_end_date_id
      AND tr.date_id = s.exec_date_id
      AND tr.order_id = s.parent_order_id
      AND tr.secondary_order_id = s.client_order_id
      AND tr.secondary_exch_exec_id = s.exch_exec_id
      AND tr.is_busted = 'N'
) tr ON TRUE;


SELECT s.exec_type,
       s.order_status,
       count(*) AS cnt_executions,

       count(*) FILTER (
           WHERE tr.found IS TRUE
       ) AS cnt_with_trade,

       count(*) FILTER (
           WHERE tr.found IS NULL
       ) AS cnt_without_trade

FROM tmp_606_test_exec s

LEFT JOIN LATERAL (
    SELECT TRUE AS found
    FROM dwh.flat_trade_record tr
    WHERE tr.date_id BETWEEN :l_start_date_id
                         AND :l_end_date_id
      AND tr.date_id = s.exec_date_id
      AND tr.order_id = s.parent_order_id
      AND tr.secondary_order_id = s.client_order_id
      AND tr.secondary_exch_exec_id = s.exch_exec_id
      AND tr.is_busted = 'N'
    LIMIT 1
) tr ON TRUE

GROUP BY s.exec_type,
         s.order_status

ORDER BY s.exec_type,
         s.order_status;


CREATE TEMP TABLE tmp_606_test_trade_ids AS
SELECT DISTINCT
       tr.trade_record_id,
       tr.date_id

FROM tmp_606_test_exec s

JOIN dwh.flat_trade_record tr
    ON tr.date_id = s.exec_date_id
   AND tr.order_id = s.parent_order_id
   AND tr.secondary_order_id = s.client_order_id
   AND tr.secondary_exch_exec_id = s.exch_exec_id
   AND tr.is_busted = 'N'
   AND tr.date_id BETWEEN :l_start_date_id
                      AND :l_end_date_id;

ANALYZE tmp_606_test_trade_ids;


SELECT count(*) AS cnt_trade_economic_rows,

       count(*) FILTER (
           WHERE ec.trade_record_id IS NOT NULL
       ) AS cnt_found,

       count(*) FILTER (
           WHERE ec.date_id = tr.date_id
       ) AS cnt_same_date,

       count(*) FILTER (
           WHERE ec.date_id <> tr.date_id
       ) AS cnt_different_date,

       count(*) FILTER (
           WHERE ec.trade_record_id IS NULL
       ) AS cnt_not_found

FROM tmp_606_test_trade_ids tr

LEFT JOIN eod_reports.ihs_markit_606_economic_fields ec
    ON ec.trade_record_id = tr.trade_record_id
   AND ec.date_id BETWEEN :l_start_date_id
                      AND :l_end_date_id;


EXPLAIN
SELECT tr.trade_record_id,
       tr.date_id AS trade_date_id,
       ec.date_id AS economic_date_id

FROM dwh.flat_trade_record tr

JOIN eod_reports.ihs_markit_606_economic_fields ec
    ON ec.trade_record_id = tr.trade_record_id

WHERE tr.date_id BETWEEN :l_start_date_id
                     AND :l_end_date_id
  AND ec.date_id BETWEEN :l_start_date_id
                     AND :l_end_date_id
  AND tr.date_id <> ec.date_id
  AND tr.is_busted = 'N'

LIMIT 100;

SET enable_memoize = off;
SET enable_bitmapscan = off;

-- Повторити Test R
BEGIN;

SET LOCAL enable_memoize = off;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT s.exec_id,
       tr.*

FROM tmp_606_test_exec s

LEFT JOIN LATERAL (
    SELECT MIN(tr.is_busted) AS is_busted,
           MAX(tr.cmta) AS cmta,
           MAX(tr.exec_broker) AS exec_broker,
           MAX(tr.exch_exec_id) AS exch_exec_id,
           MAX(tr.trade_record_id) AS trade_record_id,

           SUM(ec.payment_for_order_flow_received)
               AS payment_for_order_flow_received,

           SUM(ec.payment_for_profit_sharing_received)
               AS payment_for_profit_sharing_received,

           SUM(ec.rebate_received_for_order_execution)
               AS rebate_received_for_order_execution,

           SUM(ec.fee_paid_for_order_execution)
               AS fee_paid_for_order_execution,

           SUM(ec.net_fee_rebate)
               AS net_fee_rebate,

           SUM(ec.net_amount_paid_received)
               AS net_amount_paid_received,

           AVG(ec.net_rate_per_share)
               AS net_rate_per_share

    FROM dwh.flat_trade_record tr

    LEFT JOIN eod_reports.ihs_markit_606_economic_fields ec
        ON ec.trade_record_id = tr.trade_record_id
       AND ec.date_id = tr.date_id
       AND ec.date_id BETWEEN :l_start_date_id
                          AND :l_end_date_id

    WHERE s.exec_type IN ('F', 'G')
      AND tr.date_id BETWEEN :l_start_date_id
                         AND :l_end_date_id
      AND tr.date_id = s.exec_date_id
      AND tr.order_id = s.parent_order_id
      AND tr.secondary_order_id = s.client_order_id
      AND tr.secondary_exch_exec_id = s.exch_exec_id
      AND tr.is_busted = 'N'
) tr ON TRUE;

ROLLBACK;

RESET enable_bitmapscan;
RESET enable_memoize;


SET enable_memoize = off;
EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_jpm_str_status
WITH (parallel_workers = 4)
-- ON COMMIT DROP
    AS

SELECT ex.exec_date_id,
       ex.exec_time,
       ex.order_id,
       ex.exec_id,
       COALESCE(tr.exch_exec_id, ex.exch_exec_id) AS exch_exec_id,
       ex.exec_broker,
       ex.contra_broker,
       ex.exec_type,
       ex.order_status,
       ex.last_qty,
       ex.last_px,
       ex.leaves_qty,
       ex.cum_qty,
       COALESCE(tr.is_busted, ex.is_busted) AS is_busted,
       ex.bust_qty,
       ex.last_mkt,
       ex.exchange_id,
       e.mic_code::varchar AS mic_code,
       ex.secondary_order_id,
       ex.secondary_exch_exec_id,
       ex.account_id,
       ex.fix_message_id,
       ex.auction_id,
       ex.match_qty,
       ex.match_px,
       ex.internal_component_type,
       os.order_status_description,
       et.exec_type_description,

       CASE
           WHEN ex.order_status = '1' THEN 'L'
           WHEN ex.order_status = '2' THEN 'F'
           WHEN ex.exec_type IN ('F', 'G') THEN 'F'
           WHEN ex.order_status = '4' THEN 'C'
           WHEN ex.order_status = '5' THEN 'C'
           WHEN ex.order_status = '8' THEN 'Rj'
       END AS ord_status,

       ex.trade_liquidity_indicator,

       -- economics
       tr.payment_for_order_flow_received,
       tr.payment_for_profit_sharing_received,
       tr.rebate_received_for_order_execution,
       tr.fee_paid_for_order_execution,
       tr.net_fee_rebate,
       tr.net_amount_paid_received,
       tr.net_rate_per_share,

       -- for trades filter
       tr.trade_record_id,
       tr.cmta AS ftr_cmta,
       tr.exec_broker AS ftr_exec_broker

FROM tmp_606_jpm_str_ord s

-- JOIN dwh.execution ex
--     ON ex.order_id = s.order_id
--    AND ex.exec_date_id = s.status_date_id
--    AND ex.exec_date_id BETWEEN :l_start_date_id
--                            AND :l_end_date_id
--    AND (
--           ex.order_status IN ('1', '2', '4', '5', '8')
--        OR ex.exec_type IN ('F', 'G')
--    )
--    AND ex.exec_type <> 'y'
--    AND ex.is_parent_level = FALSE
JOIN LATERAL (
    SELECT ex.exec_date_id,
           ex.exec_time,
           ex.order_id,
           ex.exec_id,
           ex.exch_exec_id,
           ex.exec_broker,
           ex.contra_broker,
           ex.exec_type,
           ex.order_status,
           ex.last_qty,
           ex.last_px,
           ex.leaves_qty,
           ex.cum_qty,
           ex.is_busted,
           ex.bust_qty,
           ex.last_mkt,
           ex.exchange_id,
           ex.secondary_order_id,
           ex.secondary_exch_exec_id,
           ex.account_id,
           ex.fix_message_id,
           ex.auction_id,
           ex.match_qty,
           ex.match_px,
           ex.internal_component_type,
           ex.trade_liquidity_indicator

    FROM dwh.execution ex

    WHERE ex.order_id = s.order_id
      AND ex.exec_date_id = s.status_date_id
      AND ex.exec_date_id BETWEEN :l_start_date_id
                              AND :l_end_date_id
      AND (
             ex.order_status IN ('1', '2', '4', '5', '8')
          OR ex.exec_type IN ('F', 'G')
      )
      AND ex.exec_type <> 'y'
      AND ex.is_parent_level = FALSE

    OFFSET 0
) ex ON TRUE
LEFT JOIN LATERAL (
    SELECT MIN(tr.is_busted) AS is_busted,
           MAX(tr.cmta) AS cmta,
           MAX(tr.exec_broker) AS exec_broker,
           MAX(tr.exch_exec_id) AS exch_exec_id,
           MAX(tr.trade_record_id) AS trade_record_id,

           SUM(ec.payment_for_order_flow_received)
               AS payment_for_order_flow_received,

           SUM(ec.payment_for_profit_sharing_received)
               AS payment_for_profit_sharing_received,

           SUM(ec.rebate_received_for_order_execution)
               AS rebate_received_for_order_execution,

           SUM(ec.fee_paid_for_order_execution)
               AS fee_paid_for_order_execution,

           SUM(ec.net_fee_rebate)
               AS net_fee_rebate,

           SUM(ec.net_amount_paid_received)
               AS net_amount_paid_received,

           AVG(ec.net_rate_per_share)
               AS net_rate_per_share

    FROM dwh.flat_trade_record tr

    LEFT JOIN eod_reports.ihs_markit_606_economic_fields ec
        ON ec.trade_record_id = tr.trade_record_id
       AND ec.date_id = tr.date_id
       AND ec.date_id BETWEEN :l_start_date_id
                          AND :l_end_date_id

    WHERE ex.exec_type IN ('F', 'G')
      AND tr.date_id BETWEEN :l_start_date_id
                         AND :l_end_date_id
      AND tr.date_id = ex.exec_date_id
      AND tr.order_id = s.parent_order_id
      AND tr.secondary_order_id = s.client_order_id
      AND tr.secondary_exch_exec_id = ex.exch_exec_id
      AND tr.is_busted = 'N'


) tr ON TRUE

LEFT JOIN dwh.d_exec_type et
    ON ex.exec_type = et.exec_type

LEFT JOIN dwh.d_exchange e
    ON ex.exchange_id = e.exchange_id
   AND e.is_active = TRUE

LEFT JOIN dwh.d_order_status os
    ON ex.order_status::varchar = os.order_status;

RESET enable_bitmapscan;
RESET enable_memoize;

SHOW enable_bitmapscan;
SHOW enable_memoize;

select * from tmp_606_jpm_str_status


CREATE TEMP TABLE tmp_606_test_par_status AS
SELECT s.order_id,
       s.status_date_id,
       s.create_date_id,
       ex.exec_date_id,
       ex.exec_time,
       ex.order_status
FROM tmp_606_jpm_par_ord s

JOIN dwh.execution ex
    ON ex.order_id = s.order_id
   AND ex.exec_date_id BETWEEN :l_start_date_id
                           AND :l_end_date_id
   AND ex.order_status IN ('5', '8')
   AND ex.is_parent_level = TRUE;


SELECT count(*) AS cnt_total,

       count(*) FILTER (
           WHERE exec_date_id = status_date_id
       ) AS cnt_eq_status_date,

       count(*) FILTER (
           WHERE exec_date_id = create_date_id
       ) AS cnt_eq_create_date,

       count(*) FILTER (
           WHERE exec_date_id = status_date_id
             AND exec_date_id = create_date_id
       ) AS cnt_eq_both,

       count(*) FILTER (
           WHERE exec_date_id IS DISTINCT FROM status_date_id
       ) AS cnt_diff_status_date,

       count(*) FILTER (
           WHERE exec_date_id IS DISTINCT FROM create_date_id
       ) AS cnt_diff_create_date

FROM tmp_606_test_par_status;

SELECT status_date_id,
       create_date_id,
       exec_date_id,
       order_status,
       count(*)
FROM tmp_606_test_par_status
WHERE exec_date_id IS DISTINCT FROM status_date_id
   OR exec_date_id IS DISTINCT FROM create_date_id
GROUP BY 1, 2, 3, 4
ORDER BY 1, 2, 3, 4;

SELECT indexname,
       indexdef
FROM pg_indexes
WHERE schemaname = 'partitions'
  AND tablename = 'execution_20261102'
ORDER BY indexname;


CREATE TEMP TABLE tmp_606_test_par_ids AS
SELECT order_id
FROM tmp_606_jpm_par_ord
LIMIT 100000;

ANALYZE tmp_606_test_par_ids;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT ex.exec_time,
       ex.order_id,
       ex.order_status
FROM tmp_606_test_par_ids s

JOIN LATERAL (
    SELECT ex.exec_time,
           ex.order_id,
           ex.order_status
    FROM dwh.execution ex
    WHERE ex.order_id = s.order_id
      AND ex.exec_date_id BETWEEN :l_start_date_id
                              AND :l_end_date_id
      AND ex.order_status IN ('5', '8')
      AND ex.is_parent_level = TRUE
    OFFSET 0
) ex ON TRUE;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT ex.exec_time,
       ex.order_id,
       ex.order_status
FROM tmp_606_jpm_par_ord s

JOIN LATERAL (
    SELECT ex.exec_time,
           ex.order_id,
           ex.order_status
    FROM dwh.execution ex
    WHERE ex.order_id = s.order_id
      AND ex.exec_date_id = s.status_date_id
      AND ex.exec_date_id BETWEEN :l_start_date_id
                              AND :l_end_date_id
      AND ex.order_status IN ('5', '8')
      AND ex.is_parent_level = TRUE
    OFFSET 0
) ex ON TRUE;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT ex.exec_time,
       ex.order_id,
       ex.order_status

FROM (
    SELECT s.order_id,
           s.status_date_id
    FROM tmp_606_jpm_par_ord s
    ORDER BY s.status_date_id,
             s.order_id
    OFFSET 0
) s

JOIN LATERAL (
    SELECT ex.exec_time,
           ex.order_id,
           ex.order_status
    FROM dwh.execution ex
    WHERE ex.order_id = s.order_id
      AND ex.exec_date_id = s.status_date_id
      AND ex.exec_date_id BETWEEN :l_start_date_id
                              AND :l_end_date_id
      AND ex.order_status IN ('5', '8')
      AND ex.is_parent_level = TRUE
    OFFSET 0
) ex ON TRUE;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT ex.exec_time,
       ex.order_id,
       ex.order_status
FROM tmp_606_jpm_par_ord s

JOIN LATERAL (
    SELECT ex.exec_time,
           ex.order_id,
           ex.order_status
    FROM dwh.execution ex
    WHERE ex.order_id = s.order_id
      AND ex.exec_date_id = s.status_date_id
      AND ex.exec_date_id BETWEEN :l_start_date_id
                              AND :l_end_date_id
      AND ex.order_status IN ('5', '8')
      AND ex.is_parent_level = TRUE
    OFFSET 0
) ex ON TRUE;


CREATE TEMP TABLE tmp_606_jpm_par_status
WITH (parallel_workers = 4)
-- ON COMMIT DROP
AS

SELECT ex.exec_time,
       ex.order_id,
       ex.order_status

FROM tmp_606_jpm_par_ord s

JOIN LATERAL (
    SELECT ex.exec_time,
           ex.order_id,
           ex.order_status

    FROM dwh.execution ex

    WHERE ex.order_id = s.order_id
      AND ex.exec_date_id = s.status_date_id
      AND ex.exec_date_id BETWEEN :l_start_date_id
                              AND :l_end_date_id
      AND ex.order_status IN ('5', '8')
      AND ex.is_parent_level = TRUE

    OFFSET 0
) ex ON TRUE;


select src.trade_date
                      , src.order_creation_date
                      , src.order_creation_time
                      , src.parent_order_id
                      , src.order_id
                      --,  coalesce(ed.real_exchange_id,  src.ex_destination)::varchar  as  directed_venue
                      , case
                            when src.fx_ex_destination = 'BRKPT'::varchar
                                then src.target_location_id
                            else coalesce(ed.real_exchange_id, src.ex_destination)::varchar
                     end                                                                     as directed_venue
                      --,  ts.target_strategy_name  as  execution_strategy_name  ---  ???
                      , case
                            when src.fx_ex_destination = 'BRKPT'::varchar
                                then null
                            else ts.target_strategy_name
                     end                                                                     as execution_strategy_name
                      , src.sub_strategy_desc
                      --,  src.sub_strategy_id,  src.strtg_decision_reason_code  ---  ???
                      --,  sdrc.strategy_user_data  ---  ???
                      , coalesce(e.real_exchange_id, src.exchange_id)                        as destination_id
                      , (case
                             when src.instrument_type_id = 'E'
                                 then
                                 case
                                     when src.side = '1' then 'B' --  B  =  Buy
                                     when src.side = '2' then 'S' --  S  =  Sell
                                     when src.side = '?' then 'Q' --  Q  =  Buy  cover
                                     when src.side = '5' then 'P' --  P  =  Sell  Short
                                     when src.side = '6' then 'E' --  E  =  Sell  Short  Exempt
                                     when src.side = '3' then 'M' --  M  =  Buy  minus
                                     when src.side = '4' then 'L' --  L  =  Sell  Plus
                                     end
                             else
                                 case
                                     when src.side = '1' and src.open_close = 'O' and oc.put_call = '1'
                                         then 'C' --  C  =  Buy  Call  Open
                                     when src.side = '1' and src.open_close = 'C' and oc.put_call = '1'
                                         then 'D' --  D  =  Buy  Call  Closed
                                     when src.side = '1' and src.open_close = 'O' and oc.put_call = '0'
                                         then 'F' --  F  =  Buy  Put  Open
                                     when src.side = '1' and src.open_close = 'C' and oc.put_call = '0'
                                         then 'G' --  G  =  Buy  Put  Closed
                                     when src.side = '2' and src.open_close = 'O' and oc.put_call = '1'
                                         then 'H' --  H  =  Sell  Call  Open
                                     when src.side = '2' and src.open_close = 'C' and oc.put_call = '1'
                                         then 'J' --  J  =  Sell  Call  Closed
                                     when src.side = '2' and src.open_close = 'O' and oc.put_call = '0'
                                         then 'I' --  I  =  Sell  Put  Open
                                     when src.side = '2' and src.open_close = 'C' and oc.put_call = '0'
                                         then 'K' --  K  =  Sell  Put  Closed
                                     end
                     end)::varchar                                                           as side
                      --  ,  src.side  as  src_side
                      --  ,  src.open_close
                      --  ,  oc.put_call
                      --  ,  i.display_instrument_id
                      --  ,  src.instrument_type_id
                      , src.order_qty                                                        as order_size
                      , src.stop_price                                                       as stop_price
                      , src.price                                                            as limit_price
                      , 'USD'::varchar                                                       as trading_currency --  hardcode
                      , (case
                             when ot.order_type_short_name = 'MKT' then 'MKT' --  MKT  =  Market  Order
                             when ot.order_type_short_name = 'MOC' then 'MOC' --  MOC  =  Market  on  Close
                             when ot.order_type_short_name = 'LMT' then 'LMT' --  LMT  =  Limit  Order
                             when ot.order_type_short_name = 'LOC' then 'LOC' --  LOC  =  Limit  on  Close
                             when ot.order_type_short_name in ('MOO', 'LOO')
                                 then 'OPG' --  OPG  =  Market/Limit  Opening  Order
                             when ot.order_type_short_name = 'STL' then 'SLM' --  SLM  =  Stop  Limit
                             when ot.order_type_short_name = '?' then 'SLQ' --  SLQ  =  Stop  Limit  Quote
                             when ot.order_type_short_name = '?' then 'SOQ' --  SOQ  =  Stop  On  Quote
                             when ot.order_type_short_name = 'STP' then 'STP' --  STP  =  Stop  Order
                             else ot.order_type_short_name
                     end)::varchar                                                           as order_type
                      --,  src.order_type_id
                      , (case --  tag  18?
                             when src.exec_instruction = 'f' then 'ISO' --  ISO  =  Intermarket  Sweep  Order
                             when src.exec_instruction = '?' then 'RSV' --  RSV  =  Reserve  Order
                             when src.exec_instruction = 'G' then 'AON' --  AON  =  All  or  None
                             when src.exec_instruction = 'E' then 'DNI' --  DNI  =  Do  not  increase
                             when src.exec_instruction = 'F' then 'DNR' --  DNR  =  Do  not  reduce
                             when src.exec_instruction = 'n' then 'DNR' --'NRO'  --  short?  "Non-routable  orders"
                             when src.exec_instruction = 'h'
                                 then 'DNR' --'HNS'  --  short?  "Hide  Not  Slide  eligible"
                             when src.exec_instruction = '?' then 'OB' --  OB    =  Or  Better
                             when src.exec_instruction like '1%' then 'NH' --  Not  Held
                             when src.exec_instruction like '5%' then 'H' --  Held
                             when src.exec_instruction = '6'
                                 then 'ALO' --  PNP  in  dict.  >>  confluence:  Order  parameters  supported  by  exchanges
                             when src.exec_instruction = 'P' then 'FP'
                             when src.exec_instruction = 'R' then 'FR'
                             when src.exec_instruction = 'M' then 'FM' -->>  from  reporting.getEhubOats
                             when src.exec_instruction = 'B' then 'FB'
                             when src.exec_instruction = 'N' then 'FN' --  "No  Peg"
                             when src.exec_instruction = 'i'
                                 then 'IEX' --  description  is  absent  -------confluence:  SOR  Equities  -  Street  Order  Parameters--------!!!
                             when src.multileg_reporting_type = '2'
                                 then 'OPT' --  OPT  =  Complex  Option  Order  --  ???
                             else coalesce(xi.exec_instruction_name, src.exec_instruction)
                     end)::varchar                                                           as special_handling_instructions
                      --,  src.exec_instruction
                      --,  xi.exec_instruction_name
                      , (case
                             when src.sub_strategy_desc = 'SYNTPEG' then 'Y'
                             when src.exec_instruction in ('P', 'R', 'L', 'M', 'I', 'r', 'K', 'k', 'd') then 'Y'
                             when src.order_type_id = 'P' then 'Y'
                             else 'N'
                     end)::varchar                                                           as pegged_status
                      --  OrdType(40)  =  'P'  (Peg)
                      --and  COALESCE(o.exec_instruction,  'N')  not  in  ('L',  'M',  'O',  'P',  'R')  --  3)  exclude  Pegged  orders  via  ExecInstructions.  Peggeds  are  related  to  peculiar  Exchanges
                      --  18='L'  (less  aggressive  than  midpoint  and  1  tick  inside  NBBO)
                      --  when  CL.SUB_STRATEGY  =  'SYNTPEG'  then  'PEG'
                      , (case
                             when tif.tif_id = '1' then 'GTC' --  GTC  =  Good  Till  Cancelled
                             when tif.tif_id = '6' then 'GTD' --  GTD  =  Good  Till  Date
                             when tif.tif_id = '?' then 'GTM' --  GTM  =  Good  Till  Month
                             when tif.tif_id = '?' then 'GTT' --  GTT  =  Good  Till  Time
                             when tif.tif_id = '?' then 'GTW' --  GTW  =  Good  Till  Week
                             when tif.tif_id = '5' then 'GTX' --  GTX  =  GTC  +  Extended  Crossing  session
                             when tif.tif_id = '4' then 'FOK' --  FOK  =  Fill  or  Kill
                             when tif.tif_id = '0' then 'DAY' --  DAY  =  Day  Order
                             when tif.tif_id = '3' then 'IOC' --  IOC  =  Immediate  or  Cancel
                             when tif.tif_id = '2' then 'OPG' --  At  open
                             when tif.tif_id = '7' then 'CLO' --  At  close
                             when tif.tif_id = 'z' then 'IOC' --  IOC  AON
                             else coalesce(tif.tif_short_name, src.time_in_force_id)
                     end)::varchar                                                           as time_in_force
                      --,  src.time_in_force_id
                      , (case
                             when cpt.order_capacity_id = 'A' then 'AG'
                             when cpt.order_capacity_id = 'R' then 'RP'
                             when cpt.order_capacity_id = 'P' then 'OP'
                             else ac.eq_order_capacity
                     end)::varchar                                                           as capacity
                      , 'WEB'::varchar                                                       as recv_method      ---  hardcode
                      , src.client_id_text                                                   as trader           --  109  tag(ClientID)
                      , null::varchar                                                        as reporting_entity --  leave  blank
                      , ac.account_name                                                      as client_account
                      , tf.trading_firm_name                                                 as client_name
                      , (case
                             when src.order_status = '1' then 'L'
                             when src.order_status = '2' then 'F'
                             when src.order_status = '4' then 'C'
                             when src.order_status = '8' then 'Rj'
                             when src.order_status = '5' then 'Rp'
                             when src.order_status is null then 'O' --  parent  order  status
                     end)::varchar                                                           as order_status
                      , src.action_date                                                      as action_date
                      , src.action_time                                                      as action_time
                      , src.action_id                                                        as action_id
                      , src.action_qty                                                       as action_size
                      , nullif(src.execution_price, 0.0)                                     as execution_price
                      , (case when src.is_busted = 'Y' then 'B' end)::varchar                as execution_status
                      --,  src.mic_code  as  last_market
                      , coalesce(src.last_mkt_mic, src.mic_code)                             as last_market
                      , li.liquidity_indicator_type_id::varchar                              as last_liquidity   --  added,  removed  liquidity,  ...
                      --,  src.exchange_id
                      --,  src.real_exchange_id
                      --,  src.trade_liquidity_indicator
                      , null::varchar                                                        as oms_provider     --  leave  blank
                      , null::varchar                                                        as isin             --  leave  blank
                      , null::varchar                                                        as cusip            --  leave  blank
                      , i.symbol                                                             as ticker_symbol
                      , oc.opra_symbol                                                       as options_symbol
                      , oc.strike_price                                                      as strike_price
                      --,  to_char(i.last_trade_date,  'YYYY-MM-DD')::varchar  as  expiration_date
                      , to_char(i.last_trade_date, 'DD/MM/YYYY')::varchar                    as expiration_date
                      , (case
                             when src.exec_instruction like '1%' then 'NH' --  Not  Held
                             when src.exec_instruction like '5%' then 'H' --  Held
--                            else  'NH'
                     end)::varchar                                                           as held_status
                      , null::varchar                                                        as settlement_type  --  leave  blank
                      --  economics
                      , coalesce(src.payment_for_order_flow_received, '0.0000'::varchar)     as payment_for_order_flow_received
                      , coalesce(src.payment_for_profit_sharing_received, '0.0000'::varchar) as payment_for_profit_sharing_received
                      , coalesce(src.rebate_received_for_order_execution, '0.0000'::varchar) as rebate_received_for_order_execution
                      , coalesce(src.fee_paid_for_order_execution, '0.0000'::varchar)        as fee_paid_for_order_execution
                      , coalesce(src.net_fee_rebate, '0.0000'::varchar)                      as net_fee_rebate
                      , coalesce(src.net_amount_paid_received, '0.0000'::varchar)            as net_amount_paid_received
                      , coalesce(src.net_rate_per_share, '0.0000'::varchar)                  as net_rate_per_share
                      --
                      , src.further_routable_flag                                            as further_routable_flag
                      , src.ioi_flag                                                         as ioi_flag
                      , src.order_modified_ts                                                as order_modified_timestamp
                      , (case
                             when src.trading_firm_id in ('jpmjisu')
                                 then '' --coalesce(src.cmta,  src.ftr_cmta,  '352')
                             when src.trading_firm_id in ('jpmemm')
                                 then coalesce(src.cmta, src.ftr_cmta)
                             else coalesce(src.cmta, src.ftr_cmta)
                     end)                                                                    as cmta
                      --,  eb.opt_exec_broker  as  exec_broker
                      , (case
                             when src.trading_firm_id in ('jpmjisu')
                                 then '352' --'333'
                             when src.trading_firm_id in ('jpmemm')
                                 then '352'
                             when src.trading_firm_id in ('jpmgw01')
                                 then '352'
                             else eb.opt_exec_broker
                     end)                                                                    as exec_broker
                 from (select *
                       from tmp_606_jpm_src) src ---  !!!
                 --  lookups  !!!
                          left join
                      (select ed.ex_destination_code
                            , ed.instrument_type_id
                            , max(ex.real_exchange_id) as real_exchange_id
                       from dwh.d_ex_destination ed
                                join dwh.d_exchange ex
                                     on ed.exchange_id = ex.exchange_id
                       where ed.is_active = true
                         and ex.is_active = true
                       group by ed.ex_destination_code
                              , ed.instrument_type_id
                       order by 1, 2) ed
                      ON src.ex_destination = ed.ex_destination_code
                          and src.instrument_type_id = ed.instrument_type_id
                          left join dwh.d_exchange e
                                    ON src.exchange_id = e.exchange_id and e.is_active = true
                          left join dwh.d_target_strategy ts
                                    ON src.sub_strategy_id = ts.target_strategy_id
                          left join dwh.d_strategy_decision_reason_code sdrc
                                    ON src.strtg_decision_reason_code = sdrc.strategy_decision_reason_code
                          left join dwh.d_instrument i
                                    ON src.instrument_id = i.instrument_id
                          left join dwh.d_option_contract oc
                                    ON i.instrument_id = oc.instrument_id
                          left join dwh.d_order_type ot
                                    ON src.order_type_id = ot.order_type_id
                          left join staging.exec_instruction xi
                                    ON src.exec_instruction = xi.exec_instruction_id
                          left join dwh.d_time_in_force tif
                                    ON src.time_in_force_id = tif.tif_id
                          left join dwh.d_account ac
                                    ON src.account_id = ac.account_id
                          left join dwh.d_order_capacity cpt
                                    ON ac.eq_order_capacity = cpt.order_capacity_id
                          left join dwh.d_trading_firm tf
                                    ON ac.trading_firm_unq_id = tf.trading_firm_unq_id
                          left join dwh.d_liquidity_indicator li
                                    ON src.real_exchange_id = li.exchange_id and
                                       src.trade_liquidity_indicator = li.trade_liquidity_indicator and
                                       li.is_active = true
                          left join dwh.d_opt_exec_broker eb
                                    on src.opt_exec_broker_id = eb.opt_exec_broker_id
                 order by src.trade_date, src.order_creation_date, src.parent_order_id, src.order_creation_time,
                          src.order_id, src.action_time, src.action_id