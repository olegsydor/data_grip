-- https://dashfinancial.atlassian.net/browse/DS-12473
LOAD 'auto_explain';

SET client_min_messages = notice;

SET auto_explain.log_min_duration = '5s';
SET auto_explain.log_analyze = on;
SET auto_explain.log_buffers = on;
SET auto_explain.log_timing = off;
SET auto_explain.log_nested_statements = on;
SET auto_explain.log_verbose = off;
SET auto_explain.log_format = 'text';
SET auto_explain.log_level = 'notice';
SET auto_explain.sample_rate = 1;


SET auto_explain.log_min_duration = 0;

SELECT count(*)
FROM dwh.d_exchange;

SET auto_explain.log_min_duration = '5s';

SELECT *
FROM trash.so_report_ihs_markit_606a_jpm_execution_report(
    p_trading_firm_ids => ARRAY['jpmemm'],
    p_start_date_id    => 20261101,
    p_end_date_id      => 20261130
);


SELECT *
FROM trash.so_report_ihs_markit_606a_jpm_execution_report(
    p_trading_firm_ids => ARRAY['jpmemm'],
    p_start_date_id    => 20261201,
    p_end_date_id      => 20261205
);





-- DROP FUNCTION trash.so_report_ihs_markit_606a_jpm_execution_report(int4, int4, _varchar, _int8);

create function trash.so_report_ihs_markit_606a_jpm_execution_report(p_start_date_id integer default null::integer,
                                                                               p_end_date_id integer default null::integer,
                                                                               p_trading_firm_ids character varying[] default '{}'::character varying[],
                                                                               p_account_ids bigint[] default '{}'::bigint[])
    returns table
            (
                export_row text
            )
    language plpgsql
as
$function$
-- SY 20260826 https://dashfinancial.atlassian.net/browse/DS-11929 exec_type'G' has been added
-- SO 20261214 https://dashfinancial.atlassian.net/browse/DS-12473 performance improvement
declare
    l_row_cnt           integer;
    l_row_cnt_          integer;
    l_start_date_id     integer;
    l_end_date_id       integer;
    l_gtc_start_date_id integer;
    l_load_id           integer;
    l_step_id           integer;
    l_step_started_at   timestamptz;

begin

    /*  https://dashfinancial.atlassian.net/browse/DEVREQ-1153
      *  20200210  SDN:  Shannon:  Could  you  modify  the  JPM  Execution  report  so  that  the  delimiter  is  a  comma  instead  of  a  pipe?
      They  have  requested  it  be  sent  this  way  going  forward  so  the  360  report  needs  to  be  changed.
      *  20200216  SDN:  Shannon:    They  would  like  the  format  for  dates  changed  to  DD/MM/YYYY  format.    The  current  format  is  YYYY/MM/DD
      They  have  requested  it  be  sent  this  way  going  forward  so  the  360  report  needs  to  be  changed.
      *  2024031  SDN:  Made  perf  improvement.  Query  was  split  into  several  temp  tables.
      **/

    RAISE NOTICE 'PostgreSQL settings: %',
    (
        SELECT jsonb_object_agg(name, setting ||
                   COALESCE(' ' || unit, ''))
        FROM pg_settings
        WHERE name IN (
            'work_mem',
            'hash_mem_multiplier',
            'shared_buffers',
            'temp_buffers',
            'effective_cache_size',
            'random_page_cost',
            'seq_page_cost',
            'enable_memoize',
            'enable_hashjoin',
            'enable_nestloop',
            'enable_mergejoin',
            'enable_bitmapscan',
            'enable_partition_pruning',
            'enable_partitionwise_join',
            'max_parallel_workers',
            'max_parallel_workers_per_gather',
            'parallel_setup_cost',
            'parallel_tuple_cost',
            'plan_cache_mode',
            'jit',
            'jit_above_cost',
            'jit_inline_above_cost',
            'jit_optimize_above_cost',
            'track_io_timing'
        )
    );

    select nextval('public.load_timing_seq') into l_load_id;
    l_step_id := 1;

    select public.load_log(l_load_id, l_step_id, 'dash360.report_ihs_markit_606a_jpm_execution_report STARTED ===',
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

    l_gtc_start_date_id := to_char((to_date(l_start_date_id::varchar, 'YYYYMMDD')::date - interval '12  month'), 'YYYYMMDD');

    select public.load_log(l_load_id, l_step_id, left('trading_firm_ids = ' || p_trading_firm_ids::varchar, 200), 0,
                           'O')
    into l_step_id;
    select public.load_log(l_load_id, l_step_id, left('account_ids = ' || p_account_ids::varchar, 200), 0, 'O')
    into l_step_id;
    select public.load_log(l_load_id, l_step_id,
                           'Period: l_start_date_id = ' || l_start_date_id::varchar || ', l_end_date_id = ' ||
                           l_end_date_id::varchar, 0, 'O')
    into l_step_id;


    --  accounts  parallel  temp  table
    drop table if exists tmp_606_jpm_accounts;
    create temp table tmp_606_jpm_accounts
--         with (parallel_workers = 4)
--         ON COMMIT drop
    as
    select ac.account_id, ac.trading_firm_id
    from dwh.d_account ac
    where true
      and (ac.trading_firm_id = any (p_trading_firm_ids)
        or
           ac.account_id = any (p_account_ids)
        )
    --and  ac.cat_report_on_behalf_of  =  coalesce(l_is_cat_obo_account,  ac.cat_report_on_behalf_of)
    --and  case  when  l_is_cat_obo_account  is  not  null  then  ac.cat_report_on_behalf_of  =  l_is_cat_obo_account  else  true  end
    ;
    get diagnostics l_row_cnt = row_count;
    raise notice 'l_row_cnt = %', l_row_cnt;

    analyze tmp_606_jpm_accounts;

    select public.load_log(l_load_id, l_step_id, 'Accounts inserted into tmp', l_row_cnt, 'I')
    into l_step_id;

    --  street  FYC  temp  table
   DROP TABLE IF EXISTS tmp_606_fyc_base;

CREATE TEMP TABLE tmp_606_fyc_base AS
SELECT f.order_id,
       f.status_date_id,
       f.instrument_type_id,
       CASE
           WHEN f.parent_order_id IS NULL THEN 1
           ELSE 0
       END AS is_parent,
       f.parent_order_id,
       ac.trading_firm_id
FROM tmp_606_jpm_accounts ac
JOIN data_marts.f_yield_capture f
    ON f.account_id = ac.account_id
WHERE f.status_date_id BETWEEN l_start_date_id
                           AND l_end_date_id;
get diagnostics l_row_cnt = row_count;
    select public.load_log(l_load_id, l_step_id, 'tmp_606_fyc_base', l_row_cnt, 'I')
    into l_step_id;
ANALYZE tmp_606_fyc_base;


DROP TABLE IF EXISTS tmp_606_fyc_parent_routed;

CREATE TEMP TABLE tmp_606_fyc_parent_routed AS
SELECT b.order_id,
       b.status_date_id,
       to_char(f.routed_time, 'YYYYMMDD')::integer
           AS order_routed_date_id
FROM (
    SELECT DISTINCT order_id,
                    status_date_id
    FROM tmp_606_fyc_base
    WHERE is_parent = 1
    ORDER BY status_date_id, order_id
    OFFSET 0
) b
JOIN LATERAL (
    SELECT f.routed_time
    FROM data_marts.f_yield_capture f
    WHERE f.order_id = b.order_id
      AND f.status_date_id = b.status_date_id
      AND f.status_date_id BETWEEN l_start_date_id
                               AND l_end_date_id
    OFFSET 0
) f ON TRUE;
get diagnostics l_row_cnt = row_count;
    select public.load_log(l_load_id, l_step_id, 'tmp_606_fyc_parent_routed', l_row_cnt, 'I')
    into l_step_id;
ANALYZE tmp_606_fyc_parent_routed;


DROP TABLE IF EXISTS tmp_606_jpm_fyc_both_ord;

CREATE TEMP TABLE tmp_606_jpm_fyc_both_ord AS
SELECT b.order_id,
       b.status_date_id,
       b.instrument_type_id,
       b.is_parent,
       b.parent_order_id,
       b.trading_firm_id,
       r.order_routed_date_id
FROM tmp_606_fyc_base b
LEFT JOIN tmp_606_fyc_parent_routed r
    ON r.order_id = b.order_id
   AND r.status_date_id = b.status_date_id
   AND b.is_parent = 1;

    get diagnostics l_row_cnt = row_count;
    raise notice 'l_row_cnt = %', l_row_cnt;

ANALYZE tmp_606_jpm_fyc_both_ord;

DROP TABLE tmp_606_fyc_parent_routed;
DROP TABLE tmp_606_fyc_base;

    analyze tmp_606_jpm_fyc_both_ord;

    select public.load_log(l_load_id, l_step_id, 'Both FYC orders insert into tmp', l_row_cnt, 'I')
    into l_step_id;

-- ============================================================
-- AU1: Street orders base
-- ============================================================

l_step_started_at := clock_timestamp();

DROP TABLE IF EXISTS tmp_606_jpm_str_ord_base;

CREATE TEMP TABLE tmp_606_jpm_str_ord_base AS
SELECT f.status_date_id,
       f.trading_firm_id,
       f.parent_order_id AS lookup_parent_order_id,
       so.create_date_id,
       so.create_time,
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
       so.opt_exec_broker_id
FROM tmp_606_jpm_fyc_both_ord f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN l_start_date_id
                             AND l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2')
WHERE f.is_parent = 0;

GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
ANALYZE tmp_606_jpm_str_ord_base;
   select public.load_log(l_load_id, l_step_id, 'tmp_606_jpm_str_ord_base', l_row_cnt, 'I')
    into l_step_id;

RAISE NOTICE 'AU1: Street orders base: % rows, duration: %',
    l_row_cnt,
    clock_timestamp() - l_step_started_at;


-- ============================================================
-- AU2.1: Distinct parent keys
-- ============================================================

l_step_started_at := clock_timestamp();

DROP TABLE IF EXISTS tmp_606_parent_keys;

CREATE TEMP TABLE tmp_606_parent_keys AS
SELECT DISTINCT
       lookup_parent_order_id AS parent_order_id,
       create_date_id
FROM tmp_606_jpm_str_ord_base;

GET DIAGNOSTICS l_row_cnt = ROW_COUNT;

ANALYZE tmp_606_parent_keys;


RAISE NOTICE 'AU2.1: Parent keys: % rows, duration: %',
    l_row_cnt,
    clock_timestamp() - l_step_started_at;

   select public.load_log(l_load_id, l_step_id, 'tmp_606_parent_keys', l_row_cnt, 'I')
    into l_step_id;
-- ============================================================
-- AU2.2: Parent order mapping
-- ============================================================

l_step_started_at := clock_timestamp();

DROP TABLE IF EXISTS tmp_606_parent_mapping;

CREATE TEMP TABLE tmp_606_parent_mapping AS
SELECT k.parent_order_id,
       k.create_date_id,
       po.client_order_id AS parent_client_order_id
FROM tmp_606_parent_keys k
JOIN LATERAL (
    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = k.parent_order_id
          AND po.create_date_id BETWEEN l_start_date_id
                                    AND l_end_date_id
          AND po.create_date_id <= k.create_date_id
        LIMIT 1
    )

    UNION ALL

    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = k.parent_order_id
          AND po.create_date_id >= l_gtc_start_date_id
          AND po.create_date_id < l_start_date_id
        LIMIT 1
    )

    LIMIT 1
) po ON TRUE;

GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
ANALYZE tmp_606_parent_mapping;

   select public.load_log(l_load_id, l_step_id, 'tmp_606_parent_mapping', l_row_cnt, 'I')
    into l_step_id;

DROP TABLE tmp_606_parent_keys;

RAISE NOTICE 'AU2.2: Parent mapping: % rows, duration: %',
    l_row_cnt,
    clock_timestamp() - l_step_started_at;


-- ============================================================
-- AU3.1: Distinct FIX message keys
-- ============================================================

l_step_started_at := clock_timestamp();

DROP TABLE IF EXISTS tmp_606_fix_keys;

CREATE TEMP TABLE tmp_606_fix_keys AS
SELECT DISTINCT
       fix_message_id,
       create_date_id
FROM tmp_606_jpm_str_ord_base
WHERE fix_message_id IS NOT NULL;

GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
create index on tmp_606_fix_keys (create_date_id, fix_message_id);
ANALYZE tmp_606_fix_keys;

RAISE NOTICE 'AU3.1: FIX keys: % rows, duration: %',
    l_row_cnt,
    clock_timestamp() - l_step_started_at;
   select public.load_log(l_load_id, l_step_id, 'tmp_606_fix_keys', l_row_cnt, 'I')
    into l_step_id;

-- ============================================================
-- AU3.3: FIX mapping with ordered index access
-- ============================================================

l_step_started_at := clock_timestamp();
DROP TABLE IF EXISTS tmp_606_fix_mapping;

CREATE TEMP TABLE tmp_606_fix_mapping AS
SELECT k.fix_message_id,
       k.create_date_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM (
    SELECT fix_message_id,
           create_date_id
    FROM tmp_606_fix_keys
    ORDER BY create_date_id, fix_message_id
    OFFSET 0
) k
LEFT JOIN LATERAL (
    SELECT j.fix_message_jsonb ->> '439' AS so_cmta,
           j.fix_message_jsonb ->> '100' AS so_ex_dest,
           j.fix_message_jsonb ->> '143' AS so_target_location_id
    FROM fix_capture.fix_message_json j
    WHERE j.fix_message_id = k.fix_message_id
      AND j.date_id = k.create_date_id
      AND j.date_id BETWEEN l_start_date_id
                        AND l_end_date_id
    order by date_id
    LIMIT 1
) fx ON TRUE;

/*
    DROP TABLE IF EXISTS tmp_606_fix_mapping;

    CREATE TEMP TABLE tmp_606_fix_mapping AS
    SELECT k.fix_message_id,
           k.create_date_id,
           j.fix_message_jsonb ->> '439' AS so_cmta,
           j.fix_message_jsonb ->> '100' AS so_ex_dest,
           j.fix_message_jsonb ->> '143' AS so_target_location_id
    FROM tmp_606_fix_keys k
             LEFT JOIN fix_capture.fix_message_json j
                       on j.fix_message_id = k.fix_message_id
                           AND j.date_id = k.create_date_id
                           AND j.date_id BETWEEN l_start_date_id
                              AND l_end_date_id;

GET DIAGNOSTICS l_row_cnt = ROW_COUNT;
*/
ANALYZE tmp_606_fix_mapping;
   select public.load_log(l_load_id, l_step_id, 'tmp_606_fix_mapping', l_row_cnt, 'I')
    into l_step_id;
DROP TABLE tmp_606_fix_keys;

RAISE NOTICE 'AU3.3: Sorted FIX mapping: % rows, duration: %',
    l_row_cnt,
    clock_timestamp() - l_step_started_at;


-- ============================================================
-- AU4: Final street orders assembly
-- ============================================================

l_step_started_at := clock_timestamp();

DROP TABLE IF EXISTS tmp_606_jpm_str_ord;

CREATE TEMP TABLE tmp_606_jpm_str_ord
WITH (parallel_workers = 4)
AS
SELECT b.status_date_id,
       b.trading_firm_id,
       b.create_date_id,
       b.create_time,
       po.parent_client_order_id,
       b.client_order_id,
       b.parent_order_id,
       b.order_id,
       b.side,
       b.order_qty,
       b.exec_instruction,
       b.price,
       b.stop_price,
       b.ex_destination,
       b.exchange_id,
       b.multileg_reporting_type,
       b.order_type_id,
       b.fix_message_id,
       b.instrument_id,
       b.instrument_type_id,
       b.sub_strategy_id,
       b.sub_strategy_desc,
       b.strtg_decision_reason_code,
       b.open_close,
       b.time_in_force_id,
       b.account_id,
       b.client_id_text,
       fx.so_cmta               AS cmta,
       b.opt_exec_broker_id,
       fx.so_ex_dest            AS fx_ex_destination,
       fx.so_target_location_id AS target_location_id
FROM tmp_606_jpm_str_ord_base b
JOIN tmp_606_parent_mapping po
    ON po.parent_order_id = b.lookup_parent_order_id
   AND po.create_date_id = b.create_date_id
LEFT JOIN tmp_606_fix_mapping fx
    ON fx.fix_message_id = b.fix_message_id
   AND fx.create_date_id = b.create_date_id;

GET DIAGNOSTICS l_row_cnt = ROW_COUNT;

ANALYZE tmp_606_jpm_str_ord;


-- ============================================================
-- Cleanup intermediate tables
-- ============================================================

DROP TABLE tmp_606_jpm_str_ord_base;
DROP TABLE tmp_606_parent_mapping;
DROP TABLE tmp_606_fix_mapping;

RAISE NOTICE 'AU4: Street orders assembled: % rows, duration: %',
    l_row_cnt,
    clock_timestamp() - l_step_started_at;


-- ============================================================
-- Original report logging
-- ============================================================

RAISE NOTICE 'l_row_cnt = %', l_row_cnt;

SELECT public.load_log(
    l_load_id,
    l_step_id,
    'Street orders insert into tmp',
    l_row_cnt,
    'I'
)
INTO l_step_id;

    --  parent  orders  temp  table
    drop table if exists tmp_606_jpm_par_ord;
    create temp table tmp_606_jpm_par_ord
        with (parallel_workers = 4)
    as
    select f.status_date_id,
           f.trading_firm_id,
           po.create_date_id,
           po.create_time,
           po.client_order_id       as parent_client_order_id,
           null::varchar            as client_order_id,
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
           fx.po_cmta               as cmta,
           po.opt_exec_broker_id,
           fx.po_ex_dest            as fx_ex_destination,
           fx.po_target_location_id as target_location_id
    from tmp_606_jpm_fyc_both_ord f
             join lateral (
        (select po.*
         from dwh.client_order po
         where po.order_id = f.order_id
           and po.parent_order_id is null
           and po.create_date_id between l_start_date_id
             and l_end_date_id
           and po.create_date_id >= l_gtc_start_date_id
           and po.trans_type <> 'F'
           and po.multileg_reporting_type in ('1', '2')
         limit 1)
        union all
        (select po.*
         from dwh.client_order po
         where po.order_id = f.order_id
           and po.parent_order_id is null
           and po.create_date_id >= l_gtc_start_date_id
           and po.create_date_id < l_start_date_id
           and po.create_date_id <= l_end_date_id
           and po.trans_type <> 'F'
           and po.multileg_reporting_type in ('1', '2')
         limit 1)
        limit 1
        ) po on true
             left join lateral (
        select j.fix_message ->> '439' AS po_cmta,
               j.fix_message ->> '100' AS po_ex_dest,
               j.fix_message ->> '143' AS po_target_location_id
        from fix_capture.fix_message_json j
        where j.fix_message_id = po.fix_message_id
          and j.date_id between f.order_routed_date_id
            and po.create_date_id
          and j.date_id between l_gtc_start_date_id
            and l_end_date_id
        limit 1
        ) fx on true
    where f.is_parent = 1;

    get diagnostics l_row_cnt = row_count;
    raise notice 'l_row_cnt = %', l_row_cnt;

    analyze tmp_606_jpm_par_ord;

    select public.load_log(l_load_id, l_step_id, 'Parent orders insert into tmp', l_row_cnt, 'I')
    into l_step_id;

    --  street  ord  statuses  temp  table
    drop table if exists tmp_606_jpm_str_status;
    create temp table tmp_606_jpm_str_status
        with (parallel_workers = 4)
-- on commit drop
    as
    select ex.exec_date_id,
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
           COALESCE(tr.is_busted, ex.is_busted)       AS is_busted,
           ex.bust_qty,
           ex.last_mkt,
           ex.exchange_id,
           e.mic_code::varchar                        AS mic_code,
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
               END                                    AS ord_status,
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
           tr.cmta                                    AS ftr_cmta,
           tr.exec_broker                             AS ftr_exec_broker
    FROM (
    SELECT order_id,
           status_date_id,
           parent_order_id,
           client_order_id
    FROM tmp_606_jpm_str_ord
    ORDER BY status_date_id, order_id
    OFFSET 0
) s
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
          AND ex.exec_date_id BETWEEN l_start_date_id
            AND l_end_date_id
          and (
            ex.order_status in ('1', '2', '4', '5', '8')
                or ex.exec_type in ('F', 'G')
            )
          and ex.exec_type <> 'y'
          and ex.is_parent_level = false
        offset 0
        ) ex on true
             left join lateral (
        select min(tr.is_busted)                           as is_busted,
               max(tr.cmta)                                as cmta,
               max(tr.exec_broker)                         as exec_broker,
               max(tr.exch_exec_id)                        as exch_exec_id,
               max(tr.trade_record_id)                     as trade_record_id,

               sum(ec.payment_for_order_flow_received)     as payment_for_order_flow_received,

               sum(ec.payment_for_profit_sharing_received) as payment_for_profit_sharing_received,

               sum(ec.rebate_received_for_order_execution) as rebate_received_for_order_execution,

               sum(ec.fee_paid_for_order_execution)        as fee_paid_for_order_execution,

               sum(ec.net_fee_rebate)                      as net_fee_rebate,

               sum(ec.net_amount_paid_received)            as net_amount_paid_received,

               avg(ec.net_rate_per_share)                  as net_rate_per_share
        from dwh.flat_trade_record tr
                 left join eod_reports.ihs_markit_606_economic_fields ec
                           on ec.trade_record_id = tr.trade_record_id
                               and ec.date_id = tr.date_id
                               and ec.date_id between l_start_date_id
                                  and l_end_date_id
        where ex.exec_type IN ('F', 'G')
          and tr.date_id between l_start_date_id
            and l_end_date_id
          and tr.date_id = ex.exec_date_id
          and tr.order_id = s.parent_order_id
          and tr.secondary_order_id = s.client_order_id
          and tr.secondary_exch_exec_id = ex.exch_exec_id
          and tr.is_busted = 'N'
        ) tr on true
             left join dwh.d_exec_type et
                       on ex.exec_type = et.exec_type
             left join dwh.d_exchange e
                       on ex.exchange_id = e.exchange_id
                           and e.is_active = true
             left join dwh.d_order_status os
                       on ex.order_status::varchar = os.order_status;

    get diagnostics l_row_cnt = row_count;
    raise notice 'l_row_cnt = %', l_row_cnt;

    create index on tmp_606_jpm_str_status (order_id);
    analyze tmp_606_jpm_str_status;

    select public.load_log(l_load_id, l_step_id, 'Street ord statuses insert into tmp', l_row_cnt, 'I')
    into l_step_id;

    --  parent  statuses  temp  table
    drop table if exists tmp_606_jpm_par_status;
    create temp table tmp_606_jpm_par_status
        with (parallel_workers = 4)
-- on commit drop
    as

    select ex.exec_time,
           ex.order_id,
           ex.order_status
    from tmp_606_jpm_par_ord s
             join lateral (
        select ex.exec_time,
               ex.order_id,
               ex.order_status
        from dwh.execution ex
        where ex.order_id = s.order_id
          and ex.exec_date_id = s.status_date_id
          and ex.exec_date_id between l_start_date_id and l_end_date_id
          and ex.order_status in ('5', '8')
          and ex.is_parent_level = true
        offset 0
        ) ex on true;

    get diagnostics l_row_cnt = row_count;
    raise notice 'l_row_cnt = %', l_row_cnt;

    analyze tmp_606_jpm_par_status;

    select public.load_log(l_load_id, l_step_id, 'Parent statuses insert into tmp', l_row_cnt, 'I')
    into l_step_id;


    drop table if exists tmp_606_jpm_src;

    create temp table tmp_606_jpm_src
        with (parallel_workers = 4)
-- on commit drop
    as
    with active_exchange as materialized (select exchange_id,
                                                 last_mkt,
                                                 activ_exchange_code,
                                                 mic_code
                                          from dwh.d_exchange
                                          where is_active
                                            and mic_code is not null),

         map_em as (select exchange_id,
                           min(mic_code) as mic_code
                    from active_exchange
                    group by exchange_id),
         map_dlm as (select last_mkt,
                            min(mic_code) as mic_code
                     from active_exchange
                     where last_mkt is not null
                     group by last_mkt),
         map_direct as (select lookup_key,
                               min(mic_code) as mic_code
                        from (select exchange_id as lookup_key,
                                     mic_code
                              from active_exchange
                              union all
                              select mic_code as lookup_key,
                                     mic_code
                              from active_exchange) m
                        where lookup_key is not null
                        group by lookup_key),
         map_activ as materialized (select k.activ_exchange_code,
                                           m.mic_code
                                    from (select distinct activ_exchange_code
                                          from active_exchange
                                          where activ_exchange_code is not null) k
                                             cross join lateral (
                                        select de.mic_code
                                        from dwh.d_exchange de
                                        where de.activ_exchange_code = k.activ_exchange_code
                                          and de.mic_code is not null
                                          and de.is_active
                                        limit 1
                                        ) m)
    select to_char(to_date(so.status_date_id::varchar, 'YYYYMMDD'), 'DD/MM/YYYY')::varchar AS trade_date,
           to_char(to_date(so.create_date_id::varchar, 'YYYYMMDD'), 'DD/MM/YYYY')::varchar AS order_creation_date,
           to_char(so.create_time, 'HH24:MI:SS.MS')::varchar                               AS order_creation_time,
           so.parent_client_order_id                                                       AS parent_order_id,
           so.client_order_id                                                              AS order_id,
           so.ex_destination,
           so.instrument_id,
           so.instrument_type_id,
           so.sub_strategy_id,
           so.sub_strategy_desc,
           so.strtg_decision_reason_code,
           so.exchange_id,
           so.side,
           so.open_close,
           so.order_qty,
           so.price,
           so.stop_price,
           so.order_type_id,
           so.exec_instruction,
           so.multileg_reporting_type,
           so.time_in_force_id,
           so.account_id,
           so.trading_firm_id,
           ss.order_status,
           to_char(ss.exec_time, 'dd/mm/yyyy')::varchar                                    as action_date,
           to_char(ss.exec_time, 'HH24:MI:SS.MS')::varchar                                 AS action_time,
           ss.exch_exec_id                                                                 AS action_id,
           ss.is_busted,
           case
               when ss.order_status = '4'
                   then so.order_qty - ss.cum_qty
               else ss.last_qty
               end                                                                         as action_qty,
           ss.last_px                                                                      AS execution_price,
           ss.mic_code                                                                     AS mic_code,
           (
               case
                   when em.exchange_to is not null
                       then coalesce(de_em.mic_code, em.exchange_to)
                   when de.mic_code is not null
                       then de.mic_code
                   when dlm.last_mkt is not null
                       then coalesce(de_dlm.mic_code, dlm.last_mkt)
                   when de_activ.mic_code is not null
                       then de_activ.mic_code
                   else ss.last_mkt
                   end
               )::varchar                                                                  as last_mkt_mic,
           e.real_exchange_id,
           ss.trade_liquidity_indicator,
           so.client_id_text,
           'N'::varchar                                                                    AS further_routable_flag,
           'N'::varchar                                                                    AS ioi_flag,
           (
               case
                   when ss.order_status = '5'
                       then to_char(ss.exec_time, 'YYYY-MM-DD  HH24:MI:SS.MS')
                   end
               )::varchar                                                                  as order_modified_ts,
           ss.payment_for_order_flow_received::varchar as payment_for_order_flow_received,
           ss.payment_for_profit_sharing_received::varchar as payment_for_profit_sharing_received,
           ss.rebate_received_for_order_execution::varchar as rebate_received_for_order_execution,
           ss.fee_paid_for_order_execution::varchar as fee_paid_for_order_execution,
           ss.net_fee_rebate::varchar as net_fee_rebate,
           ss.net_amount_paid_received::varchar as net_amount_paid_received,
           ss.net_rate_per_share::varchar as net_rate_per_share,
           'N'                                                                             AS is_parent,
           so.cmta,
           ss.ftr_cmta,
           so.opt_exec_broker_id,
           so.fx_ex_destination,
           so.target_location_id
    from tmp_606_jpm_str_ord so
             left join tmp_606_jpm_str_status ss
                       on so.order_id = ss.order_id
             left join dwh.d_exchange e
                       on so.exchange_id = e.exchange_id
                           and e.is_active = true
             left join staging.away_exchange_mapping em
                       on ss.exchange_id = em.exchange_from
                           and ss.last_mkt = em.exchange_code
             left join map_em de_em
                       on de_em.exchange_id = em.exchange_to
             left join dwh.d_last_market dlm
                       on ss.last_mkt = dlm.last_mkt
             left join map_dlm de_dlm
                       on de_dlm.last_mkt = dlm.last_mkt
             left join map_activ de_activ
                       on de_activ.activ_exchange_code = ss.last_mkt
             left join map_direct de
                       on de.lookup_key = ss.last_mkt
    where coalesce(ss.order_status, '-1') <> '8';

    get diagnostics l_row_cnt = row_count;
    raise notice 'l_row_cnt = %', l_row_cnt;

    insert into tmp_606_jpm_src
    select to_char(to_date(po.status_date_id::varchar, 'YYYYMMDD'), 'DD/MM/YYYY')::varchar as trade_date
         , to_char(to_date(po.create_date_id::varchar, 'YYYYMMDD'), 'DD/MM/YYYY')::varchar as order_creation_date
         , to_char(po.create_time, 'HH24:MI:SS.MS')::varchar                               as order_creation_time
         , po.parent_client_order_id                                                       as parent_order_id
         , po.client_order_id                                                              as order_id
         , po.ex_destination
         , po.instrument_id
         , po.instrument_type_id
         , po.sub_strategy_id
         , po.sub_strategy_desc
         , po.strtg_decision_reason_code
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

    get diagnostics l_row_cnt_ = row_count;
    raise notice 'l_row_cnt = %', l_row_cnt_;

    analyze tmp_606_jpm_src;

    select public.load_log(l_load_id, l_step_id, 'Inserted  into  tmp_606_jpm_src  ', l_row_cnt + l_row_cnt_, 'I')
    into l_step_id;

    drop TABLE if exists tmp_606_exec_instruction;
    CREATE TEMP TABLE tmp_606_exec_instruction AS
SELECT exec_instruction_id,
       exec_instruction_name
FROM staging.exec_instruction;

ANALYZE tmp_606_exec_instruction;


    DROP TABLE IF EXISTS tmp_606_instrument_ids;

CREATE TEMP TABLE tmp_606_instrument_ids AS
SELECT DISTINCT instrument_id
FROM tmp_606_jpm_src
WHERE instrument_id IS NOT NULL;

ANALYZE tmp_606_instrument_ids;

DROP TABLE IF EXISTS tmp_606_instrument_mapping;

CREATE TEMP TABLE tmp_606_instrument_mapping AS
SELECT k.instrument_id,
       i.symbol,
       i.last_trade_date,
       oc.put_call,
       oc.opra_symbol,
       oc.strike_price

FROM tmp_606_instrument_ids k

LEFT JOIN LATERAL (
    SELECT i.instrument_id,
           i.symbol,
           i.last_trade_date
    FROM dwh.d_instrument i
    WHERE i.instrument_id = k.instrument_id
    OFFSET 0
) i ON TRUE

LEFT JOIN LATERAL (
    SELECT oc.put_call,
           oc.opra_symbol,
           oc.strike_price
    FROM dwh.d_option_contract oc
    WHERE oc.instrument_id = i.instrument_id
    OFFSET 0
) oc ON TRUE;
ANALYZE tmp_606_instrument_mapping;

    drop table if exists t_result;
    create temp table t_result as
    select src.trade_date
         , src.order_creation_date
         , src.order_creation_time
         , src.parent_order_id
         , src.order_id
         , case
               when src.fx_ex_destination = 'BRKPT'::varchar
                   then src.target_location_id
               else coalesce(ed.real_exchange_id, src.ex_destination)::varchar
        end                                                                     as directed_venue
         , case
               when src.fx_ex_destination = 'BRKPT'::varchar
                   then null
               else ts.target_strategy_name
        end                                                                     as execution_strategy_name
         , src.sub_strategy_desc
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
                        when src.side = '1' and src.open_close = 'O' and im.put_call = '1'
                            then 'C' --  C  =  Buy  Call  Open
                        when src.side = '1' and src.open_close = 'C' and im.put_call = '1'
                            then 'D' --  D  =  Buy  Call  Closed
                        when src.side = '1' and src.open_close = 'O' and im.put_call = '0'
                            then 'F' --  F  =  Buy  Put  Open
                        when src.side = '1' and src.open_close = 'C' and im.put_call = '0'
                            then 'G' --  G  =  Buy  Put  Closed
                        when src.side = '2' and src.open_close = 'O' and im.put_call = '1'
                            then 'H' --  H  =  Sell  Call  Open
                        when src.side = '2' and src.open_close = 'C' and im.put_call = '1'
                            then 'J' --  J  =  Sell  Call  Closed
                        when src.side = '2' and src.open_close = 'O' and im.put_call = '0'
                            then 'I' --  I  =  Sell  Put  Open
                        when src.side = '2' and src.open_close = 'C' and im.put_call = '0'
                            then 'K' --  K  =  Sell  Put  Closed
                        end
        end)::varchar                                                           as side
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
         , (case
                when src.sub_strategy_desc = 'SYNTPEG' then 'Y'
                when src.exec_instruction in ('P', 'R', 'L', 'M', 'I', 'r', 'K', 'k', 'd') then 'Y'
                when src.order_type_id = 'P' then 'Y'
                else 'N'
        end)::varchar                                                           as pegged_status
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
         , null::varchar                                                        as oms_provider     --  leave  blank
         , null::varchar                                                        as isin             --  leave  blank
         , null::varchar                                                        as cusip            --  leave  blank
         , im.symbol                                                             as ticker_symbol
         , im.opra_symbol                                                       as options_symbol
         , im.strike_price                                                      as strike_price
         , to_char(im.last_trade_date, 'DD/MM/YYYY')::varchar                    as expiration_date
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
    from tmp_606_jpm_src src
             left join
         (select ed.ex_destination_code
               , ed.instrument_type_id
               , max(ex.real_exchange_id) as real_exchange_id
          from dwh.d_ex_destination ed
                   join dwh.d_exchange ex
                        on ed.exchange_id = ex.exchange_id
          where ed.is_active
            and ex.is_active
          group by ed.ex_destination_code, ed.instrument_type_id
          order by 1, 2) ed on src.ex_destination = ed.ex_destination_code and src.instrument_type_id = ed.instrument_type_id
             left join dwh.d_exchange e
                       on src.exchange_id = e.exchange_id and e.is_active = true
             left join dwh.d_target_strategy ts
                       on src.sub_strategy_id = ts.target_strategy_id
             left join dwh.d_strategy_decision_reason_code sdrc
                       on src.strtg_decision_reason_code = sdrc.strategy_decision_reason_code
            LEFT JOIN tmp_606_instrument_mapping im ON src.instrument_id = im.instrument_id
             left join dwh.d_order_type ot
                       on src.order_type_id = ot.order_type_id
LEFT JOIN tmp_606_exec_instruction xi
    ON src.exec_instruction = xi.exec_instruction_id
             left join dwh.d_time_in_force tif
                       on src.time_in_force_id = tif.tif_id
             left join dwh.d_account ac
                       on src.account_id = ac.account_id
             left join dwh.d_order_capacity cpt
                       on ac.eq_order_capacity = cpt.order_capacity_id
             left join dwh.d_trading_firm tf
                       on ac.trading_firm_unq_id = tf.trading_firm_unq_id
             left join dwh.d_liquidity_indicator li
                       on src.real_exchange_id = li.exchange_id and
                          src.trade_liquidity_indicator = li.trade_liquidity_indicator and
                          li.is_active = true
             left join dwh.d_opt_exec_broker eb
                       on src.opt_exec_broker_id = eb.opt_exec_broker_id;

 get diagnostics l_row_cnt = row_count;
    raise notice 'l_row_cnt = %', l_row_cnt;

    analyze t_result;

    select public.load_log(l_load_id, l_step_id, 't_result prepared ', l_row_cnt, 'I')
    into l_step_id;

    create index on t_result (trade_date, order_creation_date, parent_order_id, order_creation_time, order_id, action_time, action_id);

    select public.load_log(l_load_id, l_step_id, 'Index on t_result created', l_row_cnt, 'I')
    into l_step_id;

    return query
        select 'Trade  Date,Order  Creation  Date,Order  Creation  Time,Parent  Order_ID,Order  ID,Directed  Venue,Execution  Strategy  Name,Destination  ID,Side,Order  Size,Stop  Price,Limit  Price,Trading  Currency,Order  Type,Special  Handling  Instructions,Pegged  Status,Time  in  Force,Capacity,Recv_Method,Trader,Reporting  Entity,Client  Account,Client  Name,Order  Status,Action  Date,Action  Time,Action  ID,Action  Size,Execution  Price,Execution  Status,Last  Market,Last  Liquidity,OMS  provider,ISIN,Cusip,Ticker  Symbol,Options  Symbol,Strike  Price(Options),Expiration  Date(Options),Held  Status,Settlement  Type,Payment  for  Order  Flow  Received,Payment  for  Profit  Sharing  Received,Rebate  received  for  Order  execution,Fee  paid  for  Order  execution,Net  Fee/Rebate,Net  Amount  Paid/Received,Net  Rate(Per  Share),Further  Routable  Flag,IOI  Flag,Order  Modified  Timestamp,CMTA,Exec  Broker'::text;
    return query
        select array_to_string(array [
                                   s.trade_date::varchar , --  as  "Trade  Date"
                                   s.order_creation_date::varchar , --  as  "Order  Creation  Date"
                                   s.order_creation_time::varchar , --  as  "Order  Creation  Time"
                                   s.parent_order_id::varchar , --  as  "Parent  Order_ID"
                                   s.order_id::varchar , --  as  "Order  ID"
                                   s.directed_venue::varchar , --  as  "Directed  Venue"
                                   s.execution_strategy_name::varchar , --  as  "Execution  Strategy  Name"
                                   s.destination_id::varchar , --  as  "Destination  ID"
                                   s.side::varchar , --  as  "Side"
                                   s.order_size::varchar , --  as  "Order  Size"
                                   s.stop_price::varchar , --  as  "Stop  Price"
                                   s.limit_price::varchar , --  as  "Limit  Price"
                                   s.trading_currency::varchar , --  as  "Trading  Currency"
                                   s.order_type::varchar , --  as  "Order  Type"
                                   s.special_handling_instructions::varchar , --  as  "Special  Handling  Instructions"
                                   s.pegged_status::varchar , --  as  "Pegged  Status"
                                   s.time_in_force::varchar , --  as  "Time  in  Force"
                                   s.capacity::varchar , --  as  "Capacity"
                                   s.recv_method::varchar , --  as  "Recv_Method"
                                   s.trader::varchar , --  as  "Trader"
                                   s.reporting_entity::varchar , --  as  "Reporting  Entity"
                                   s.client_account::varchar , --  as  "Client  Account"
                                   s.client_name::varchar , --  as  "Client  Name"
                                   s.order_status::varchar , --  as  "Order  Status"
                                   s.action_date::varchar , --  as  "Action  Date"
                                   s.action_time::varchar , --  as  "Action  Time"
                                   s.action_id::varchar , --  as  "Action  ID"
                                   s.action_size::varchar , --  as  "Action  Size"
                                   s.execution_price::varchar , --  as  "Execution  Price"
                                   s.execution_status::varchar , --  as  "Execution  Status"
                                   s.last_market::varchar , --  as  "Last  Market"
                                   s.last_liquidity::varchar , --  as  "Last  Liquidity"
                                   s.oms_provider::varchar , --  as  "OMS  provider"
                                   s.isin::varchar , --  as  "ISIN"
                                   s.cusip::varchar , --  as  "Cusip"
                                   s.ticker_symbol::varchar , --  as  "Ticker  Symbol"
                                   s.options_symbol::varchar , --  as  "Options  Symbol"
                                   s.strike_price::varchar , --  as  "Strike  Price(Options)"
                                   s.expiration_date::varchar , --  as  "Expiration  Date(Options)"
                                   s.held_status::varchar , --  as  "Held  Status"
                                   s.settlement_type::varchar , --  as  "Settlement  Type"
                                   s.payment_for_order_flow_received::varchar , --  as  "Payment  for  Order  Flow  Received"
                                   s.payment_for_profit_sharing_received::varchar , --  as  "Payment  for  Profit  Sharing  Received"
                                   s.rebate_received_for_order_execution::varchar , --  as  "Rebate  received  for  Order  execution"
                                   s.fee_paid_for_order_execution::varchar , --  as  "Fee  paid  for  Order  execution"
                                   s.net_fee_rebate::varchar , --  as  "Net  Fee/Rebate"
                                   s.net_amount_paid_received::varchar , --  as  "Net  Amount  Paid/Received"
                                   s.net_rate_per_share::varchar , --  as  "Net  Rate(Per  Share)"
                                   s.further_routable_flag::varchar , --  as  "Further  Routable  Flag"
                                   s.ioi_flag::varchar , --  as  "IOI  Flag"
                                   s.order_modified_timestamp::varchar , --  as  "Order  Modified  Timestamp"
                                   s.cmta::varchar , --  as  "CMTA"
                                   s.exec_broker::varchar --  as  "Exec  Broker"
                                   ], ',', '')
                   as roe
        from t_result s
        order by s.trade_date, s.order_creation_date, s.parent_order_id, s.order_creation_time,
                 s.order_id, s.action_time, s.action_id;

    select public.load_log(l_load_id, l_step_id, 'dash360.report_ihs_markit_606a_jpm_execution_report FINISHED===',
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


WITH de AS (
    SELECT exchange_id,
           last_mkt,
           activ_exchange_code,
           mic_code
    FROM dwh.d_exchange
    WHERE is_active
      AND mic_code IS NOT NULL
),
mapping AS (
    SELECT 'de_em' AS mapping_type,
           exchange_id AS lookup_key,
           mic_code
    FROM de

    UNION ALL

    SELECT 'de_dlm',
           last_mkt,
           mic_code
    FROM de

    UNION ALL

    SELECT 'de_activ',
           activ_exchange_code,
           mic_code
    FROM de

    UNION ALL

    SELECT 'de',
           exchange_id,
           mic_code
    FROM de

    UNION ALL

    SELECT 'de',
           mic_code,
           mic_code
    FROM de
)
SELECT mapping_type,
       lookup_key,
       count(*) AS cnt,
       count(DISTINCT mic_code) AS cnt_distinct_mic,
       array_agg(DISTINCT mic_code) AS mic_codes
FROM mapping
WHERE lookup_key IS NOT NULL
GROUP BY mapping_type,
         lookup_key
HAVING count(*) > 1
ORDER BY mapping_type,
         cnt_distinct_mic DESC,
         cnt DESC;



WITH conflict_codes AS (
    SELECT DISTINCT activ_exchange_code AS last_mkt
    FROM dwh.d_exchange
    WHERE is_active
      AND mic_code IS NOT NULL
      AND activ_exchange_code IS NOT NULL
    GROUP BY activ_exchange_code
    HAVING count(DISTINCT mic_code) > 1
)
SELECT c.last_mkt,

       ARRAY(
           SELECT DISTINCT de.mic_code
           FROM dwh.d_exchange de
           WHERE de.is_active
             AND de.mic_code IS NOT NULL
             AND (
                    de.exchange_id = c.last_mkt
                 OR de.mic_code = c.last_mkt
             )
       ) AS direct_mic_codes,

       EXISTS (
           SELECT 1
           FROM dwh.d_last_market dlm
           WHERE dlm.last_mkt = c.last_mkt
       ) AS exists_in_last_market,

       ARRAY(
           SELECT DISTINCT de.mic_code
           FROM dwh.d_exchange de
           WHERE de.is_active
             AND de.mic_code IS NOT NULL
             AND de.last_mkt = c.last_mkt
       ) AS dlm_mic_codes

FROM conflict_codes c
ORDER BY c.last_mkt;


SELECT ss.exchange_id,
       ss.last_mkt,
       count(*) AS cnt
FROM tmp_606_jpm_str_status ss
WHERE ss.last_mkt IN ('DX', 'Q', 'BT')
  AND ss.order_status IS DISTINCT FROM '8'
GROUP BY ss.exchange_id,
         ss.last_mkt
ORDER BY ss.last_mkt,
         cnt DESC;


SHOW enable_memoize;
SHOW enable_bitmapscan;
SHOW enable_hashjoin;
SHOW enable_nestloop;
SHOW work_mem;
SHOW hash_mem_multiplier;


SELECT *
FROM staging.away_exchange_mapping
WHERE exchange_from = 'ISEF'
  AND exchange_code = 'Q';

SET enable_memoize = on;

SHOW enable_memoize;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_jpm_src
WITH (parallel_workers = 4)
-- ON COMMIT DROP
AS

WITH active_exchange AS MATERIALIZED (
    SELECT exchange_id,
           last_mkt,
           activ_exchange_code,
           mic_code
    FROM dwh.d_exchange
    WHERE is_active
      AND mic_code IS NOT NULL
),

map_em AS (
    SELECT exchange_id,
           MIN(mic_code) AS mic_code
    FROM active_exchange
    GROUP BY exchange_id
),

map_dlm AS (
    SELECT last_mkt,
           MIN(mic_code) AS mic_code
    FROM active_exchange
    WHERE last_mkt IS NOT NULL
    GROUP BY last_mkt
),

map_direct AS (
    SELECT lookup_key,
           MIN(mic_code) AS mic_code
    FROM (
        SELECT exchange_id AS lookup_key,
               mic_code
        FROM active_exchange

        UNION ALL

        SELECT mic_code AS lookup_key,
               mic_code
        FROM active_exchange
    ) m
    WHERE lookup_key IS NOT NULL
    GROUP BY lookup_key
),

map_activ AS MATERIALIZED (
    SELECT k.activ_exchange_code,
           m.mic_code
    FROM (
        SELECT DISTINCT activ_exchange_code
        FROM active_exchange
        WHERE activ_exchange_code IS NOT NULL
    ) k

    CROSS JOIN LATERAL (
        SELECT de.mic_code
        FROM dwh.d_exchange de
        WHERE de.activ_exchange_code = k.activ_exchange_code
          AND de.mic_code IS NOT NULL
          AND de.is_active
        LIMIT 1
    ) m
)

SELECT
       TO_CHAR(
           TO_DATE(so.status_date_id::varchar, 'YYYYMMDD'),
           'DD/MM/YYYY'
       )::varchar AS trade_date,

       TO_CHAR(
           TO_DATE(so.create_date_id::varchar, 'YYYYMMDD'),
           'DD/MM/YYYY'
       )::varchar AS order_creation_date,

       TO_CHAR(
           so.create_time,
           'HH24:MI:SS.MS'
       )::varchar AS order_creation_time,

       so.parent_client_order_id AS parent_order_id,
       so.client_order_id AS order_id,
       so.ex_destination,
       so.instrument_id,
       so.instrument_type_id,
       so.sub_strategy_id,
       so.sub_strategy_desc,
       so.strtg_decision_reason_code,
       so.exchange_id,
       so.side,
       so.open_close,
       so.order_qty,
       so.price,
       so.stop_price,
       so.order_type_id,
       so.exec_instruction,
       so.multileg_reporting_type,
       so.time_in_force_id,
       so.account_id,
       so.trading_firm_id,
       ss.order_status,

       TO_CHAR(
           ss.exec_time,
           'DD/MM/YYYY'
       )::varchar AS action_date,

       TO_CHAR(
           ss.exec_time,
           'HH24:MI:SS.MS'
       )::varchar AS action_time,

       ss.exch_exec_id AS action_id,
       ss.is_busted,

       CASE
           WHEN ss.order_status = '4'
               THEN so.order_qty - ss.cum_qty
           ELSE ss.last_qty
       END AS action_qty,

       ss.last_px AS execution_price,
       ss.mic_code AS mic_code,

       (
           CASE
               WHEN em.exchange_to IS NOT NULL
                   THEN COALESCE(de_em.mic_code, em.exchange_to)

               WHEN de.mic_code IS NOT NULL
                   THEN de.mic_code

               WHEN dlm.last_mkt IS NOT NULL
                   THEN COALESCE(de_dlm.mic_code, dlm.last_mkt)

               WHEN de_activ.mic_code IS NOT NULL
                   THEN de_activ.mic_code

               ELSE ss.last_mkt
           END
       )::varchar AS last_mkt_mic,

       e.real_exchange_id,
       ss.trade_liquidity_indicator,
       so.client_id_text,
       'N'::varchar AS further_routable_flag,
       'N'::varchar AS ioi_flag,

       (
           CASE
               WHEN ss.order_status = '5'
                   THEN TO_CHAR(
                       ss.exec_time,
                       'YYYY-MM-DD  HH24:MI:SS.MS'
                   )
               ELSE NULL
           END
       )::varchar AS order_modified_ts,

       ss.payment_for_order_flow_received::varchar,
       ss.payment_for_profit_sharing_received::varchar,
       ss.rebate_received_for_order_execution::varchar,
       ss.fee_paid_for_order_execution::varchar,
       ss.net_fee_rebate::varchar,
       ss.net_amount_paid_received::varchar,
       ss.net_rate_per_share::varchar,

       'N' AS is_parent,
       so.cmta,
       ss.ftr_cmta,
       so.opt_exec_broker_id,
       so.fx_ex_destination,
       so.target_location_id

FROM tmp_606_jpm_str_ord so

LEFT JOIN tmp_606_jpm_str_status ss
    ON so.order_id = ss.order_id

LEFT JOIN dwh.d_exchange e
    ON so.exchange_id = e.exchange_id
   AND e.is_active = TRUE

LEFT JOIN staging.away_exchange_mapping em
    ON ss.exchange_id = em.exchange_from
   AND ss.last_mkt = em.exchange_code

LEFT JOIN map_em de_em
    ON de_em.exchange_id = em.exchange_to

LEFT JOIN dwh.d_last_market dlm
    ON ss.last_mkt = dlm.last_mkt

LEFT JOIN map_dlm de_dlm
    ON de_dlm.last_mkt = dlm.last_mkt

LEFT JOIN map_activ de_activ
    ON de_activ.activ_exchange_code = ss.last_mkt

LEFT JOIN map_direct de
    ON de.lookup_key = ss.last_mkt

WHERE COALESCE(ss.order_status, '-1') <> '8';



SELECT count(*) AS cnt_total,

       count(DISTINCT parent_order_id)
           AS cnt_unique_parent,

       count(DISTINCT (parent_order_id, create_date_id))
           AS cnt_unique_parent_date,

       count(DISTINCT fix_message_id)
           AS cnt_unique_fix,

       count(DISTINCT (fix_message_id, create_date_id))
           AS cnt_unique_fix_date

FROM tmp_606_jpm_str_ord;

SELECT indexname,
       indexdef
FROM pg_indexes
WHERE schemaname = 'dwh'
  AND tablename = 'd_option_contract'
ORDER BY indexname;


CREATE TEMP TABLE tmp_606_exec_instruction AS
SELECT exec_instruction_id,
       exec_instruction_name
FROM staging.exec_instruction;

ANALYZE tmp_606_exec_instruction;

SELECT count(*),
       count(DISTINCT exec_instruction_id)
FROM tmp_606_exec_instruction;


DROP TABLE IF EXISTS tmp_606_instrument_ids;

CREATE TEMP TABLE tmp_606_instrument_ids AS
SELECT DISTINCT instrument_id
FROM tmp_606_jpm_src
WHERE instrument_id IS NOT NULL;

ANALYZE tmp_606_instrument_ids;

SELECT count(*)
FROM tmp_606_instrument_ids;


DROP TABLE IF EXISTS tmp_606_instrument_mapping;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_instrument_mapping AS
SELECT k.instrument_id,
       i.symbol,
       i.last_trade_date,
       oc.put_call,
       oc.opra_symbol,
       oc.strike_price

FROM tmp_606_instrument_ids k

LEFT JOIN LATERAL (
    SELECT i.instrument_id,
           i.symbol,
           i.last_trade_date
    FROM dwh.d_instrument i
    WHERE i.instrument_id = k.instrument_id
    OFFSET 0
) i ON TRUE

LEFT JOIN LATERAL (
    SELECT oc.put_call,
           oc.opra_symbol,
           oc.strike_price
    FROM dwh.d_option_contract oc
    WHERE oc.instrument_id = i.instrument_id
    OFFSET 0
) oc ON TRUE;
ANALYZE tmp_606_instrument_mapping;

SELECT count(*) AS cnt_total,
       count(DISTINCT instrument_id) AS cnt_unique,
       count(opra_symbol) AS cnt_with_opra_symbol,
       count(symbol) AS cnt_with_symbol
FROM tmp_606_instrument_mapping;


SELECT count(*) AS cnt_total,
       count(*) FILTER (
           WHERE f.parent_order_id
               IS DISTINCT FROM so.parent_order_id
       ) AS cnt_different_parent
FROM tmp_606_jpm_fyc_both_ord f
JOIN tmp_606_jpm_str_ord so
    ON so.order_id = f.order_id
WHERE f.is_parent = 0;


DROP TABLE IF EXISTS tmp_606_jpm_str_ord_base;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_jpm_str_ord_base AS
SELECT f.status_date_id,
       f.trading_firm_id,
       f.parent_order_id AS lookup_parent_order_id,
       so.create_date_id,
       so.create_time,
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
       so.opt_exec_broker_id
FROM tmp_606_jpm_fyc_both_ord f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN l_start_date_id AND l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2')
WHERE f.is_parent = 0;

ANALYZE tmp_606_jpm_str_ord_base;

DROP TABLE IF EXISTS tmp_606_parent_keys;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_parent_keys AS
SELECT DISTINCT
       lookup_parent_order_id AS parent_order_id,
       create_date_id
FROM tmp_606_jpm_str_ord_base;

ANALYZE tmp_606_parent_keys;


DROP TABLE IF EXISTS tmp_606_parent_mapping;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_parent_mapping AS
SELECT k.parent_order_id,
       k.create_date_id,
       po.client_order_id AS parent_client_order_id
FROM tmp_606_parent_keys k
JOIN LATERAL (
    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = k.parent_order_id
          AND po.create_date_id BETWEEN l_start_date_id and l_end_date_id
          AND po.create_date_id <= k.create_date_id
        LIMIT 1
    )

    UNION ALL

    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = k.parent_order_id
          AND po.create_date_id >= l_gtc_start_date_id
          AND po.create_date_id < l_start_date_id
        LIMIT 1
    )

    LIMIT 1
) po ON TRUE;

ANALYZE tmp_606_parent_mapping;
DROP TABLE IF EXISTS tmp_606_fix_keys;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_fix_keys AS
SELECT DISTINCT
       fix_message_id,
       create_date_id
FROM tmp_606_jpm_str_ord_base
WHERE fix_message_id IS NOT NULL;

ANALYZE tmp_606_fix_keys;


DROP TABLE IF EXISTS tmp_606_fix_mapping;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_fix_mapping AS
SELECT k.fix_message_id,
       k.create_date_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM tmp_606_fix_keys k
LEFT JOIN LATERAL (
    SELECT j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fix_capture.fix_message_json j
    WHERE j.fix_message_id = k.fix_message_id
      AND j.date_id = k.create_date_id
      AND j.date_id BETWEEN l_start_date_id and l_end_date_id
    LIMIT 1
) fx ON TRUE;

SELECT schemaname,
       tablename,
       attname,
       correlation
FROM pg_stats
WHERE schemaname = 'fc_partitions'
  AND tablename LIKE 'fix_message_json_202611%'
  AND attname = 'fix_message_id'
ORDER BY tablename;


DROP TABLE IF EXISTS tmp_606_fix_mapping;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_fix_mapping AS
SELECT k.fix_message_id,
       k.create_date_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM (
    SELECT fix_message_id,
           create_date_id
    FROM tmp_606_fix_keys
    ORDER BY create_date_id, fix_message_id
    OFFSET 0
) k
LEFT JOIN LATERAL (
    SELECT j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fix_capture.fix_message_json j
    WHERE j.fix_message_id = k.fix_message_id
      AND j.date_id = k.create_date_id
      AND j.date_id BETWEEN l_start_date_id and l_end_date_id
    LIMIT 1
) fx ON TRUE;
ANALYZE tmp_606_fix_mapping;


ANALYZE tmp_606_jpm_str_ord_base;
ANALYZE tmp_606_parent_mapping;
ANALYZE tmp_606_fix_mapping;

CREATE UNIQUE INDEX tmp_606_parent_mapping_uk
    ON tmp_606_parent_mapping (
        parent_order_id,
        create_date_id
    );

CREATE UNIQUE INDEX tmp_606_fix_mapping_uk
    ON tmp_606_fix_mapping (
        fix_message_id,
        create_date_id
    );

ANALYZE tmp_606_parent_mapping;
ANALYZE tmp_606_fix_mapping;

DROP TABLE IF EXISTS tmp_606_jpm_str_ord_v2;
SET join_collapse_limit = 1;
RESET join_collapse_limit;
DROP INDEX IF EXISTS pg_temp.tmp_606_parent_mapping_uk;
DROP INDEX IF EXISTS pg_temp.tmp_606_fix_mapping_uk;
EXPLAIN --(ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_jpm_str_ord_v2
WITH (parallel_workers = 4)
AS
SELECT b.status_date_id,
       b.trading_firm_id,
       b.create_date_id,
       b.create_time,
       po.parent_client_order_id,
       b.client_order_id,
       b.parent_order_id,
       b.order_id,
       b.side,
       b.order_qty,
       b.exec_instruction,
       b.price,
       b.stop_price,
       b.ex_destination,
       b.exchange_id,
       b.multileg_reporting_type,
       b.order_type_id,
       b.fix_message_id,
       b.instrument_id,
       b.instrument_type_id,
       b.sub_strategy_id,
       b.sub_strategy_desc,
       b.strtg_decision_reason_code,
       b.open_close,
       b.time_in_force_id,
       b.account_id,
       b.client_id_text,
       fx.so_cmta               AS cmta,
       b.opt_exec_broker_id,
       fx.so_ex_dest            AS fx_ex_destination,
       fx.so_target_location_id AS target_location_id

FROM tmp_606_jpm_str_ord_base b

LEFT JOIN tmp_606_fix_mapping fx
    ON fx.fix_message_id = b.fix_message_id
   AND fx.create_date_id = b.create_date_id

JOIN tmp_606_parent_mapping po
    ON po.parent_order_id = b.lookup_parent_order_id
   AND po.create_date_id = b.create_date_id;


SELECT count(*) AS cnt_total,

       count(*) FILTER (
           WHERE old.order_id IS NULL
       ) AS cnt_only_new,

       count(*) FILTER (
           WHERE new.order_id IS NULL
       ) AS cnt_only_old,

       count(*) FILTER (
           WHERE old.order_id IS NOT NULL
             AND new.order_id IS NOT NULL
             AND old.* IS DISTINCT FROM new.*
       ) AS cnt_different

FROM tmp_606_jpm_str_ord old

FULL JOIN tmp_606_jpm_str_ord_v2 new
    ON old.order_id = new.order_id;











DROP TABLE IF EXISTS tmp_606_jpm_str_ord_base;

CREATE TEMP TABLE tmp_606_jpm_str_ord_base AS
SELECT f.status_date_id,
       f.trading_firm_id,
       f.parent_order_id AS lookup_parent_order_id,
       so.create_date_id,
       so.create_time,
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
       so.opt_exec_broker_id
FROM tmp_606_jpm_fyc_both_ord f
JOIN dwh.client_order so
    ON so.order_id = f.order_id
   AND so.parent_order_id IS NOT NULL
   AND so.create_date_id BETWEEN l_start_date_id AND l_end_date_id
   AND so.trans_type <> 'F'
   AND so.multileg_reporting_type IN ('1', '2')
WHERE f.is_parent = 0;

ANALYZE tmp_606_jpm_str_ord_base;

DROP TABLE IF EXISTS tmp_606_parent_keys;

CREATE TEMP TABLE tmp_606_parent_keys AS
SELECT DISTINCT
       lookup_parent_order_id AS parent_order_id,
       create_date_id
FROM tmp_606_jpm_str_ord_base;

ANALYZE tmp_606_parent_keys;


DROP TABLE IF EXISTS tmp_606_parent_mapping;

CREATE TEMP TABLE tmp_606_parent_mapping AS
SELECT k.parent_order_id,
       k.create_date_id,
       po.client_order_id AS parent_client_order_id
FROM tmp_606_parent_keys k
JOIN LATERAL (
    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = k.parent_order_id
          AND po.create_date_id BETWEEN l_start_date_id and l_end_date_id
          AND po.create_date_id <= k.create_date_id
        LIMIT 1
    )

    UNION ALL

    (
        SELECT po.client_order_id
        FROM dwh.client_order po
        WHERE po.order_id = k.parent_order_id
          AND po.create_date_id >= l_gtc_start_date_id
          AND po.create_date_id < l_start_date_id
        LIMIT 1
    )

    LIMIT 1
) po ON TRUE;

ANALYZE tmp_606_parent_mapping;
DROP TABLE IF EXISTS tmp_606_fix_keys;

CREATE TEMP TABLE tmp_606_fix_keys AS
SELECT DISTINCT
       fix_message_id,
       create_date_id
FROM tmp_606_jpm_str_ord_base
WHERE fix_message_id IS NOT NULL;

ANALYZE tmp_606_fix_keys;

DROP TABLE IF EXISTS tmp_606_fix_mapping;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_fix_mapping AS
SELECT k.fix_message_id,
       k.create_date_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM (
    SELECT fix_message_id,
           create_date_id
    FROM tmp_606_fix_keys
    ORDER BY create_date_id, fix_message_id
    OFFSET 0
) k
LEFT JOIN LATERAL (
    SELECT j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fix_capture.fix_message_json j
    WHERE j.fix_message_id = k.fix_message_id
      AND j.date_id = k.create_date_id
      AND j.date_id BETWEEN l_start_date_id and l_end_date_id
    LIMIT 1
) fx ON TRUE;

ANALYZE tmp_606_jpm_str_ord_base;
ANALYZE tmp_606_parent_mapping;
ANALYZE tmp_606_fix_mapping;


DROP TABLE IF EXISTS tmp_606_jpm_str_ord;
CREATE TEMP TABLE tmp_606_jpm_str_ord
WITH (parallel_workers = 4)
AS
SELECT b.status_date_id,
       b.trading_firm_id,
       b.create_date_id,
       b.create_time,
       po.parent_client_order_id,
       b.client_order_id,
       b.parent_order_id,
       b.order_id,
       b.side,
       b.order_qty,
       b.exec_instruction,
       b.price,
       b.stop_price,
       b.ex_destination,
       b.exchange_id,
       b.multileg_reporting_type,
       b.order_type_id,
       b.fix_message_id,
       b.instrument_id,
       b.instrument_type_id,
       b.sub_strategy_id,
       b.sub_strategy_desc,
       b.strtg_decision_reason_code,
       b.open_close,
       b.time_in_force_id,
       b.account_id,
       b.client_id_text,
       fx.so_cmta               AS cmta,
       b.opt_exec_broker_id,
       fx.so_ex_dest            AS fx_ex_destination,
       fx.so_target_location_id AS target_location_id

FROM tmp_606_jpm_str_ord_base b

LEFT JOIN tmp_606_fix_mapping fx
    ON fx.fix_message_id = b.fix_message_id
   AND fx.create_date_id = b.create_date_id

JOIN tmp_606_parent_mapping po
    ON po.parent_order_id = b.lookup_parent_order_id
   AND po.create_date_id = b.create_date_id;



SELECT c.relname,
       c.reltuples::bigint AS estimated_rows,
       c.relpages AS heap_pages,
       pg_size_pretty(
           pg_relation_size(c.oid)
       ) AS heap_size,
       pg_size_pretty(
           pg_indexes_size(c.oid)
       ) AS indexes_size,
       pg_size_pretty(
           pg_total_relation_size(c.oid)
       ) AS total_size
FROM pg_class c
JOIN pg_namespace n
    ON n.oid = c.relnamespace
WHERE n.nspname = 'fc_partitions'
  AND c.relname ~ '^fix_message_json_202611[0-9]{2}$'
  AND c.relkind = 'r'
ORDER BY c.relname;

SELECT c.relname,
       c.reltuples::bigint AS estimated_rows,
       pg_get_expr(
           c.relpartbound,
           c.oid
       ) AS partition_bound,
       pg_size_pretty(
           pg_relation_size(c.oid)
       ) AS heap_size
FROM pg_class c
JOIN pg_inherits i
    ON i.inhrelid = c.oid
WHERE i.inhparent =
      'data_marts.f_yield_capture'::regclass
  AND c.relname ~ '^f_yield_capture_2026(1030|11[0-9]{2})$'
ORDER BY c.relname;


SELECT schemaname,
       tablename,
       indexname,
       indexdef
FROM pg_indexes
WHERE tablename = 'f_yield_capture_20261105'
ORDER BY indexname;


SELECT schemaname,
       tablename,
       attname,
       n_distinct,
       correlation
FROM pg_stats
WHERE tablename IN (
    'f_yield_capture_20261105',
    'execution_20261105'
)
AND attname IN (
    'account_id',
    'order_id',
    'status_date_id',
    'exec_date_id'
)
ORDER BY tablename, attname;


SELECT c.relname,
       c.relpages,
       c.relallvisible,
       round(
           100.0 * c.relallvisible
           / nullif(c.relpages, 0),
           2
       ) AS all_visible_pct
FROM pg_class c
JOIN pg_namespace n
    ON n.oid = c.relnamespace
WHERE n.nspname = 'dm_partitions'
  AND c.relname ~ '^f_yield_capture_2026(1030|11[0-9]{2})$'
  AND c.relkind = 'r'
ORDER BY c.relname;


DROP TABLE IF EXISTS tmp_606_jpm_fyc_both_ord_v2;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_jpm_fyc_both_ord_v2 AS

-- Street orders: candidate for Index Only Scan
SELECT f.order_id,
       f.status_date_id,
       f.instrument_type_id,
       0 AS is_parent,
       f.parent_order_id,
       ac.trading_firm_id,
       NULL::integer AS order_routed_date_id
FROM tmp_606_jpm_accounts ac
JOIN data_marts.f_yield_capture f
    ON f.account_id = ac.account_id
WHERE f.status_date_id BETWEEN 20261101 AND 20261130
  AND f.parent_order_id IS NOT NULL

UNION ALL

-- Parent orders: routed_time is required
SELECT f.order_id,
       f.status_date_id,
       f.instrument_type_id,
       1 AS is_parent,
       f.parent_order_id,
       ac.trading_firm_id,
       to_char(f.routed_time, 'YYYYMMDD')::integer
           AS order_routed_date_id
FROM tmp_606_jpm_accounts ac
JOIN data_marts.f_yield_capture f
    ON f.account_id = ac.account_id
WHERE f.status_date_id BETWEEN 20261101 AND 20261130
  AND f.parent_order_id IS NULL;


DROP TABLE IF EXISTS tmp_606_fix_test_keys;

CREATE TEMP TABLE tmp_606_fix_test_keys AS
SELECT DISTINCT fix_message_id
FROM tmp_606_jpm_str_ord
WHERE create_date_id = 20261105
  AND fix_message_id IS NOT NULL
ORDER BY fix_message_id
LIMIT 100000;

ANALYZE tmp_606_fix_test_keys;


DROP TABLE IF EXISTS tmp_606_fix_test_batches;

CREATE TEMP TABLE tmp_606_fix_test_batches AS
SELECT batch_id,
       array_agg(
           fix_message_id ORDER BY fix_message_id
       ) AS fix_ids
FROM (
    SELECT fix_message_id,
           (row_number() OVER (
               ORDER BY fix_message_id
           ) - 1) / 10000 AS batch_id
    FROM tmp_606_fix_test_keys
) k
GROUP BY batch_id;

ANALYZE tmp_606_fix_test_batches;

EXPLAIN
SELECT fx.fix_message_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM tmp_606_fix_test_batches b
CROSS JOIN LATERAL (
    SELECT j.fix_message_id,
           j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fc_partitions.fix_message_json_20261105 j
    WHERE j.fix_message_id = ANY(b.fix_ids)
      AND j.date_id = 20261105
    OFFSET 0
) fx;


SELECT schemaname,
       tablename,
       attname,
       n_distinct,
       correlation
FROM pg_stats
WHERE tablename IN (
    'f_yield_capture_20261105',
    'execution_20261105'
)
AND attname IN (
    'account_id',
    'order_id',
    'status_date_id',
    'exec_date_id'
)
ORDER BY tablename, attname;


DROP TABLE IF EXISTS tmp_606_fyc_base;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_fyc_base AS
SELECT f.order_id,
       f.status_date_id,
       f.instrument_type_id,
       CASE
           WHEN f.parent_order_id IS NULL THEN 1
           ELSE 0
       END AS is_parent,
       f.parent_order_id,
       ac.trading_firm_id
FROM tmp_606_jpm_accounts ac
JOIN data_marts.f_yield_capture f
    ON f.account_id = ac.account_id
WHERE f.status_date_id BETWEEN 20261101
                           AND 20261130;

ANALYZE tmp_606_fyc_base;


DROP TABLE IF EXISTS tmp_606_fyc_parent_routed;

EXPLAIN
CREATE TEMP TABLE tmp_606_fyc_parent_routed AS
SELECT b.order_id,
       b.status_date_id,
       to_char(f.routed_time, 'YYYYMMDD')::integer
           AS order_routed_date_id
FROM (
    SELECT DISTINCT order_id,
                    status_date_id
    FROM tmp_606_fyc_base
    WHERE is_parent = 1
    ORDER BY status_date_id, order_id
    OFFSET 0
) b
JOIN LATERAL (
    SELECT f.routed_time
    FROM data_marts.f_yield_capture f
    WHERE f.order_id = b.order_id
      AND f.status_date_id = b.status_date_id
      AND f.status_date_id BETWEEN 20261101
                               AND 20261130
    OFFSET 0
) f ON TRUE;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT j.fix_message_id,
       j.fix_message ->> '439' AS so_cmta,
       j.fix_message ->> '100' AS so_ex_dest,
       j.fix_message ->> '143' AS so_target_location_id
FROM (
    SELECT fix_message_id
    FROM tmp_606_fix_test_keys
    ORDER BY fix_message_id
    OFFSET 0
) k
JOIN LATERAL (
    SELECT j.fix_message_id,
           j.fix_message
    FROM fc_partitions.fix_message_json_20261105 j
    WHERE j.fix_message_id = k.fix_message_id
      AND j.date_id = 20261105
    LIMIT 1
) j ON TRUE;


EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT fx.fix_message_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM tmp_606_fix_test_batches b
CROSS JOIN LATERAL (
    SELECT j.fix_message_id,
           j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fc_partitions.fix_message_json_20261105 j
    WHERE j.fix_message_id = ANY(b.fix_ids)
      AND j.date_id = 20261105
    OFFSET 0
) fx;


BEGIN;

SET LOCAL enable_indexscan = off;
SET LOCAL enable_indexonlyscan = off;
SET LOCAL enable_bitmapscan = on;
SET LOCAL enable_seqscan = off;

EXPLAIN
SELECT fx.fix_message_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM tmp_606_fix_test_batches b
CROSS JOIN LATERAL (
    SELECT j.fix_message_id,
           j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fc_partitions.fix_message_json_20261105 j
    WHERE j.fix_message_id = ANY(b.fix_ids)
      AND j.date_id = 20261105
    OFFSET 0
) fx;

ROLLBACK;


SELECT schemaname,
       tablename,
       correlation
FROM pg_stats
WHERE schemaname = 'partitions'
  AND tablename ~ '^execution_202611[0-9]{2}$'
  AND attname = 'order_id'
ORDER BY tablename;


DROP TABLE IF EXISTS tmp_606_fyc_parent_routed;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_fyc_parent_routed AS
SELECT b.order_id,
       b.status_date_id,
       to_char(f.routed_time, 'YYYYMMDD')::integer
           AS order_routed_date_id
FROM (
    SELECT DISTINCT order_id,
                    status_date_id
    FROM tmp_606_fyc_base
    WHERE is_parent = 1
    ORDER BY status_date_id, order_id
    OFFSET 0
) b
JOIN LATERAL (
    SELECT f.routed_time
    FROM data_marts.f_yield_capture f
    WHERE f.order_id = b.order_id
      AND f.status_date_id = b.status_date_id
      AND f.status_date_id BETWEEN 20261101
                               AND 20261130
    OFFSET 0
) f ON TRUE;


BEGIN;

SET LOCAL enable_indexscan = off;
SET LOCAL enable_indexonlyscan = off;
SET LOCAL enable_bitmapscan = on;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
SELECT fx.fix_message_id,
       fx.so_cmta,
       fx.so_ex_dest,
       fx.so_target_location_id
FROM tmp_606_fix_test_batches b
CROSS JOIN LATERAL (
    SELECT j.fix_message_id,
           j.fix_message ->> '439' AS so_cmta,
           j.fix_message ->> '100' AS so_ex_dest,
           j.fix_message ->> '143' AS so_target_location_id
    FROM fc_partitions.fix_message_json_20261105 j
    WHERE j.fix_message_id = ANY(b.fix_ids)
      AND j.date_id = 20261105
    OFFSET 0
) fx;

ROLLBACK;


drop table if exists tmp_606_jpm_str_status_v2;
EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
    create temp table tmp_606_jpm_str_status_v2
        with (parallel_workers = 4)
-- on commit drop
    as
    select ex.exec_date_id,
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
           COALESCE(tr.is_busted, ex.is_busted)       AS is_busted,
           ex.bust_qty,
           ex.last_mkt,
           ex.exchange_id,
           e.mic_code::varchar                        AS mic_code,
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
               END                                    AS ord_status,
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
           tr.cmta                                    AS ftr_cmta,
           tr.exec_broker                             AS ftr_exec_broker
        FROM (
            SELECT order_id,
                   status_date_id,
                   parent_order_id,
                   client_order_id
            FROM tmp_606_jpm_str_ord
            ORDER BY status_date_id, order_id
            OFFSET 0
        ) s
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
          and (
            ex.order_status in ('1', '2', '4', '5', '8')
                or ex.exec_type in ('F', 'G')
            )
          and ex.exec_type <> 'y'
          and ex.is_parent_level = false
        offset 0
        ) ex on true
             left join lateral (
        select min(tr.is_busted)                           as is_busted,
               max(tr.cmta)                                as cmta,
               max(tr.exec_broker)                         as exec_broker,
               max(tr.exch_exec_id)                        as exch_exec_id,
               max(tr.trade_record_id)                     as trade_record_id,

               sum(ec.payment_for_order_flow_received)     as payment_for_order_flow_received,

               sum(ec.payment_for_profit_sharing_received) as payment_for_profit_sharing_received,

               sum(ec.rebate_received_for_order_execution) as rebate_received_for_order_execution,

               sum(ec.fee_paid_for_order_execution)        as fee_paid_for_order_execution,

               sum(ec.net_fee_rebate)                      as net_fee_rebate,

               sum(ec.net_amount_paid_received)            as net_amount_paid_received,

               avg(ec.net_rate_per_share)                  as net_rate_per_share
        from dwh.flat_trade_record tr
                 left join eod_reports.ihs_markit_606_economic_fields ec
                           on ec.trade_record_id = tr.trade_record_id
                               and ec.date_id = tr.date_id
                               and ec.date_id between :l_start_date_id
                                  and :l_end_date_id
        where ex.exec_type IN ('F', 'G')
          and tr.date_id between :l_start_date_id
            and :l_end_date_id
          and tr.date_id = ex.exec_date_id
          and tr.order_id = s.parent_order_id
          and tr.secondary_order_id = s.client_order_id
          and tr.secondary_exch_exec_id = ex.exch_exec_id
          and tr.is_busted = 'N'
        ) tr on true
             left join dwh.d_exec_type et
                       on ex.exec_type = et.exec_type
             left join dwh.d_exchange e
                       on ex.exchange_id = e.exchange_id
                           and e.is_active = true
             left join dwh.d_order_status os
                       on ex.order_status::varchar = os.order_status;


ANALYZE tmp_606_fyc_parent_routed;

DROP TABLE IF EXISTS tmp_606_jpm_fyc_both_ord_v3;

EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)
CREATE TEMP TABLE tmp_606_jpm_fyc_both_ord_v3 AS
SELECT b.order_id,
       b.status_date_id,
       b.instrument_type_id,
       b.is_parent,
       b.parent_order_id,
       b.trading_firm_id,
       r.order_routed_date_id
FROM tmp_606_fyc_base b
LEFT JOIN tmp_606_fyc_parent_routed r
    ON r.order_id = b.order_id
   AND r.status_date_id = b.status_date_id
   AND b.is_parent = 1;

ANALYZE tmp_606_jpm_fyc_both_ord_v3;


SELECT count(*) AS cnt_total,

       count(*) FILTER (
           WHERE old.order_id IS NULL
       ) AS cnt_only_new,

       count(*) FILTER (
           WHERE new.order_id IS NULL
       ) AS cnt_only_old,

       count(*) FILTER (
           WHERE old.order_id IS NOT NULL
             AND new.order_id IS NOT NULL
             AND (
                 ROW(
                     old.instrument_type_id,
                     old.is_parent,
                     old.parent_order_id,
                     old.trading_firm_id
                 )
                 IS DISTINCT FROM
                 ROW(
                     new.instrument_type_id,
                     new.is_parent,
                     new.parent_order_id,
                     new.trading_firm_id
                 )
                 OR (
                     old.is_parent = 1
                     AND old.order_routed_date_id
                         IS DISTINCT FROM
                         new.order_routed_date_id
                 )
             )
       ) AS cnt_different

FROM tmp_606_jpm_fyc_both_ord old

FULL JOIN tmp_606_jpm_fyc_both_ord_v3 new
    ON old.order_id = new.order_id
   AND old.status_date_id = new.status_date_id;

SELECT count(*) AS cnt_total,

       count(*) FILTER (
           WHERE old.exec_id IS NULL
       ) AS cnt_only_new,

       count(*) FILTER (
           WHERE new.exec_id IS NULL
       ) AS cnt_only_old,

       count(*) FILTER (
           WHERE old.exec_id IS NOT NULL
             AND new.exec_id IS NOT NULL
             AND old.* IS DISTINCT FROM new.*
       ) AS cnt_different

FROM tmp_606_jpm_str_status old

FULL JOIN tmp_606_jpm_str_status_v2 new
    ON old.exec_id = new.exec_id
   AND old.exec_date_id = new.exec_date_id;

drop function if exists trash.get_3_tags;
create or replace function trash.get_3_tags(in_fix_message_id bigint, in_date_id integer)
    returns table
            (
                cmta               text,
                ex_dest            text,
                target_location_id text
            )
    language plpgsql
    stable parallel safe
as
$function$
begin
    return query
        select j.fix_message ->> '439' as cmta,
               j.fix_message ->> '100' as ex_dest,
               j.fix_message ->> '143' as target_location_id
        select *
        from fix_capture.fix_message_json j
        where j.fix_message_id = in_fix_message_id
          and j.date_id = in_date_id
        limit 1;
end;
$function$
;