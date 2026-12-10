select * from LIQUIDITY_INDICATOR
    where EXCHANGE_ID = 'EPRL'
and TRADE_LIQUIDITY_INDICATOR = 'eR';



INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Early Session, Removes Liquidity, Displayed Retail Order (All Tapes)', 'EPRL', 'N', 2, 'eR',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Late Session, Removes Liquidity, Displayed Retail Order (All Tapes)', 'EPRL', 'N', 2, 'fR',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Early Session, Removes Liquidity, Non-Displayed Retail Order (All Tapes)', 'EPRL', 'Y', 2, 'er',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Late Session, Removes Liquidity, Non-Displayed Retail Order (All Tapes)', 'EPRL', 'Y', 2, 'fr',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Removes Retail Liquidity, Displayed Order (All Tapes)', 'EPRL', 'N', 2, 'RT', to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Early Session, Removes Retail Liquidity, Displayed Order (All Tapes)', 'EPRL', 'N', 2, 'eT',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Late Session, Removes Retail Liquidity, Displayed Order (All Tapes)', 'EPRL', 'N', 2, 'fT',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Removes Retail Liquidity, Non-Displayed Order (All Tapes)', 'EPRL', 'Y', 2, 'Rt',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Early Session, Removes Retail Liquidity, Non-Displayed Order (All Tapes)', 'EPRL', 'Y', 2, 'et',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Late Session, Removes Retail Liquidity, Non-Displayed Order (All Tapes)', 'EPRL', 'Y', 2, 'ft',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Early Session, Removes Liquidity at Midpoint, Midpoint Peg Order (All Tapes)', 'EPRL', 'Y', 2, 'ep',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Late Session, Removes Liquidity at Midpoint, Midpoint Peg Order (All Tapes)', 'EPRL', 'Y', 2, 'fp',
        to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('Not Applicable', 'EPRL', 'N', NULL, 0, to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('NBBO Setter', 'EPRL', 'N', 1, 1, to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('NBBO Joiner', 'EPRL', 'N', 1, 2, to_date('27-04-26', 'DD-MM-YY'));

INSERT INTO LIQUIDITY_INDICATOR
(DESCRIPTION, EXCHANGE_ID, IS_GREY, LIQUIDITY_INDICATOR_TYPE_ID, TRADE_LIQUIDITY_INDICATOR, CREATE_TIME)
values ('NBBO First Joiner', 'EPRL', 'N', 1, 3, to_date('27-04-26', 'DD-MM-YY'));

commit

create table GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR  as
select *
from GENESIS2_QA_20100601.LIQUIDITY_INDICATOR;

-- alter table GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR add constraint PK_so_LIQUIDITY_INDICATOR
--         primary key (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR);

select * from GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR
where EXCHANGE_ID = 'AMEX' and TRADE_LIQUIDITY_INDICATOR = 'Add Regular Limit Order/Market Maker Quote'
;

INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY,
                                                         CREATE_TIME)
values ('AMEX', 'A', 'Add Regular Limit Order/Market Maker Quote', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AD', 'Add Directed Market Maker Quote', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AL', 'Add Regular Lead/Primary Specialist Market Maker Quote (5 Lot Guarantee)', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AS', 'Add Specialist/e-Specialist Market Maker Quote', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AZ', 'Add Sub Dollar Execution', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AML', 'Add MPL Order', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AMZ', 'Add MPL Sub Dollar Execution', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AND', 'Add Non-Displayed Order', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ANZ', 'Add Non-Displayed Sub Dollar Execution', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AB',
        'Add Non-routable Limit Order/Market Maker Quote – Working at different price than display price at time of execution',
        1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AT', 'Add Tracking Order', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ASPZ', 'Add Limit Order Setting New NBBO with Priority – Subdollar', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AJPZ', 'Add Limit Order Joining NBBO with Priority – Subdollar', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ASP', 'Add Limit Order/Market Maker Quote Setting New NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ASPD', 'Add Directed Market Maker Quote Setting New NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ASPL',
        'Add Lead Lead/Primary Specialist Market Maker Quote Setting New NBBO with Priority (5 Lot Guarantee)', 1, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ASPS', 'Add Specialist/e-Specialist Market Maker Quote Setting New NBBO with Priority', 1, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AJP', 'Add Limit Order/Market Maker Quote Joining NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AJPD', 'Add Directed Market Maker Quote Joining NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AJPL',
        'Add Lead Lead/Primary Specialist Market Maker Quote Joining NBBO with Priority (5 Lot Guarantee)', 1, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AJPS', 'Add Specialist/e-Specialist Market Maker Quote Joining NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ASB', 'Add Limit Order/Market Maker Quote Setting New BBO ', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ASBD', 'Add Directed Market Maker Quote Setting New BBO', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ASBL', 'Add Lead Lead/Primary Specialist Market Maker Quote Setting New BBO (5 Lot Guarantee)', 1, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ASBS', 'Add Specialist/e-Specialist Market Maker Quote Setting New BBO', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ARE', 'Add Retail Provider (TargetSubID/57 = RET)', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AREZ', 'Add Retail Provider Sub Dollar (TargetSubID/57 = RET)', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ARP', 'Add Retail Provider RPI Order', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ARM', 'Add MPL Retail Provider', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ADB', 'Add Discretionary Peg Order – at prices between the same side PBBO and midpoint', 1, 'Y',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ADM', 'Add Discretionary Peg Order – at the midpoint', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ADZ', 'Add Discretionary Peg Order – at the same side PBBO or below same side PBBO', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ADR', 'Add d-Order when Providing Discretion', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'AC', 'Add Capital Commitment Order (NYSE DMM only)', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'R', 'Remove Regular Limit or Market', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RZ', 'Remove Sub Dollar ', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RI', 'Remove Regular Limit IOC', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RIZ', 'Remove Sub Dollar IOC', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RML', 'Remove MPL Order', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RMZ', 'Remove Sub Dollar MPL Order', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RBN',
        'Remove when executing at prices better than the contra-side NBBO - for orders qualifying as R, RI or RND', 2,
        'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RBNZ',
        'Remove when executing at prices better than the contra-side NBBO Sub Dollar - for orders qualifying as RZ, RIZ or RNZ',
        2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RND', 'Remove Non-Displayed Order', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RNZ', 'Remove Non-Displayed Sub Dollar Execution', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RRT', 'Remove Retail Taker Order (Retail Order Type 1, Type 2)', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RRM', 'Remove MPL Retail Taker (TargetSubID/57 = RET)', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RDB', 'Remove Discretionary Peg Order – on arrival/re-sweeping at prices other than midpoint', 2, 'Y',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RDM', 'Remove Discretionary Peg Order – on arrival/re-sweeping at the midpoint', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RDZ',
        'Remove Discretionary Peg Order – on arrival/re-sweeping at same side PBBO or below same side PBBO', 2, 'Y',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RDA', 'Remove d-Order on Arrival/Repricing or Providing Discretion as Aggressor', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'RL', 'Remove Leg Markets by Complex Order ', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'OM', 'Market Day and MOO', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'OMZ', 'Market Day and MOO - Sub Dollar', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'OL',
        'Limit orders/Market Maker Quotes (all participants); Additional manual PRIN interest (NYSE DMM only)', 4, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'OLZ', 'Limit orders (all participants) Additional manual PRIN interest (NYSE DMM only) - Sub Dollar',
        4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'O', 'LOO and Opening D-Order (NYSE only)', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'OZ', 'LOO and Opening D-Order (NYSE only) - Sub Dollar', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'OIO', 'Imbalance Offset ', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'OIOZ', 'Sub-Dollar Imbalance Offset', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOA', 'Routed - NYSE American Options Execution', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOP', 'Routed - NYSE Arca Options Execution', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOB', 'Routed - BOX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOC', 'Routed - CBOE', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOD', 'Routed - MIAX Emerald', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOE', 'Routed - CBOE EDGX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOG', 'Routed - MX2 ', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOH', 'Routed - NASDAQ GEMX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOI', 'Routed - NASDAQ ISE', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOJ', 'Routed - NASDAQ MRX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOM', 'Routed - MIAX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOQ', 'Routed - NASDAQ', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOR', 'Routed - MIAX Pearl', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOS', 'Routed - MIAX Sapphire', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOT', 'Routed - NASDAQ BX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOU', 'Routed - MEMX ', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOV', 'Routed - IEX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOW', 'Routed - CBOE C2', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOX', 'Routed - NASDAQ PHLX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'XOZ', 'Routed - CBOE BZX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'Z', 'Limit IOC Cross (Cross Execution only)', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZB', 'Participated in NYSE Floor Broker Cross Execution', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZBZ', 'Participated in NYSE Floor Broker Cross Execution Sub Dollar', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZT', 'Limit QCT Cross', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZTZ', 'Limit QCT Cross Sub Dollar', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZC', 'Customer to Customer Cross (Activation pending rule approval)', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZQ', 'Qualified Contingent Cross (QCC)', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZPI', 'CUBE PI - Initiating', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZPR', 'CUBE PI - GTX Response', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZPRU', 'CUBE PI - Unrelated Response', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZPC', 'CUBE PI - Contra', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZSI', 'AON CUBE - Initiating', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZSR', 'AON CUBE - GTX Response', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZSRU', 'AON CUBE - Unrelated Response', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZSC', 'AON CUBE Contra', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZOS', 'Single Leg Outcry', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'ZOC', 'Complex Outcry', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'BA', 'BOLD Add', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('AMEX', 'BR', 'BOLD Remove', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'A', 'Add Regular Limit Order/Market Maker Quote', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AD', 'Add Directed Market Maker Quote', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AL', 'Add Regular Lead/Primary Specialist Market Maker Quote (5 Lot Guarantee)', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AS', 'Add Specialist/e-Specialist Market Maker Quote', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AZ', 'Add Sub Dollar Execution', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AML', 'Add MPL Order', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AMZ', 'Add MPL Sub Dollar Execution', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AND', 'Add Non-Displayed Order', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ANZ', 'Add Non-Displayed Sub Dollar Execution', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AB',
        'Add Non-routable Limit Order/Market Maker Quote – Working at different price than display price at time of execution',
        1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AT', 'Add Tracking Order', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ASPZ', 'Add Limit Order Setting New NBBO with Priority – Subdollar', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AJPZ', 'Add Limit Order Joining NBBO with Priority – Subdollar', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ASP', 'Add Limit Order/Market Maker Quote Setting New NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ASPD', 'Add Directed Market Maker Quote Setting New NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ASPL',
        'Add Lead Lead/Primary Specialist Market Maker Quote Setting New NBBO with Priority (5 Lot Guarantee)', 1, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ASPS', 'Add Specialist/e-Specialist Market Maker Quote Setting New NBBO with Priority', 1, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AJP', 'Add Limit Order/Market Maker Quote Joining NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AJPD', 'Add Directed Market Maker Quote Joining NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AJPL',
        'Add Lead Lead/Primary Specialist Market Maker Quote Joining NBBO with Priority (5 Lot Guarantee)', 1, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AJPS', 'Add Specialist/e-Specialist Market Maker Quote Joining NBBO with Priority', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ASB', 'Add Limit Order/Market Maker Quote Setting New BBO ', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ASBD', 'Add Directed Market Maker Quote Setting New BBO', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ASBL', 'Add Lead Lead/Primary Specialist Market Maker Quote Setting New BBO (5 Lot Guarantee)', 1, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ASBS', 'Add Specialist/e-Specialist Market Maker Quote Setting New BBO', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ARE', 'Add Retail Provider (TargetSubID/57 = RET)', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AREZ', 'Add Retail Provider Sub Dollar (TargetSubID/57 = RET)', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ARP', 'Add Retail Provider RPI Order', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ARM', 'Add MPL Retail Provider', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ADB', 'Add Discretionary Peg Order – at prices between the same side PBBO and midpoint', 1, 'Y',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ADM', 'Add Discretionary Peg Order – at the midpoint', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ADZ', 'Add Discretionary Peg Order – at the same side PBBO or below same side PBBO', 1, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ADR', 'Add d-Order when Providing Discretion', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'AC', 'Add Capital Commitment Order (NYSE DMM only)', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'R', 'Remove Regular Limit or Market', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RZ', 'Remove Sub Dollar ', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RI', 'Remove Regular Limit IOC', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RIZ', 'Remove Sub Dollar IOC', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RML', 'Remove MPL Order', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RMZ', 'Remove Sub Dollar MPL Order', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RBN',
        'Remove when executing at prices better than the contra-side NBBO - for orders qualifying as R, RI or RND', 2,
        'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RBNZ',
        'Remove when executing at prices better than the contra-side NBBO Sub Dollar - for orders qualifying as RZ, RIZ or RNZ',
        2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RND', 'Remove Non-Displayed Order', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RNZ', 'Remove Non-Displayed Sub Dollar Execution', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RRT', 'Remove Retail Taker Order (Retail Order Type 1, Type 2)', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RRM', 'Remove MPL Retail Taker (TargetSubID/57 = RET)', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RDB', 'Remove Discretionary Peg Order – on arrival/re-sweeping at prices other than midpoint', 2, 'Y',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RDM', 'Remove Discretionary Peg Order – on arrival/re-sweeping at the midpoint', 2, 'Y', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RDZ',
        'Remove Discretionary Peg Order – on arrival/re-sweeping at same side PBBO or below same side PBBO', 2, 'Y',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RDA', 'Remove d-Order on Arrival/Repricing or Providing Discretion as Aggressor', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'RL', 'Remove Leg Markets by Complex Order ', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'OM', 'Market Day and MOO', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'OMZ', 'Market Day and MOO - Sub Dollar', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'OL',
        'Limit orders/Market Maker Quotes (all participants); Additional manual PRIN interest (NYSE DMM only)', 4, 'N',
        SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'OLZ', 'Limit orders (all participants) Additional manual PRIN interest (NYSE DMM only) - Sub Dollar',
        4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'O', 'LOO and Opening D-Order (NYSE only)', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'OZ', 'LOO and Opening D-Order (NYSE only) - Sub Dollar', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'OIO', 'Imbalance Offset ', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'OIOZ', 'Sub-Dollar Imbalance Offset', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOA', 'Routed - NYSE American Options Execution', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOP', 'Routed - NYSE Arca Options Execution', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOB', 'Routed - BOX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOC', 'Routed - CBOE', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOD', 'Routed - MIAX Emerald', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOE', 'Routed - CBOE EDGX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOG', 'Routed - MX2 ', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOH', 'Routed - NASDAQ GEMX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOI', 'Routed - NASDAQ ISE', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOJ', 'Routed - NASDAQ MRX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOM', 'Routed - MIAX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOQ', 'Routed - NASDAQ', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOR', 'Routed - MIAX Pearl', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOS', 'Routed - MIAX Sapphire', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOT', 'Routed - NASDAQ BX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOU', 'Routed - MEMX ', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOV', 'Routed - IEX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOW', 'Routed - CBOE C2', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOX', 'Routed - NASDAQ PHLX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'XOZ', 'Routed - CBOE BZX', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'Z', 'Limit IOC Cross (Cross Execution only)', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZB', 'Participated in NYSE Floor Broker Cross Execution', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZBZ', 'Participated in NYSE Floor Broker Cross Execution Sub Dollar', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZT', 'Limit QCT Cross', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZTZ', 'Limit QCT Cross Sub Dollar', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZC', 'Customer to Customer Cross (Activation pending rule approval)', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZQ', 'Qualified Contingent Cross (QCC)', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZPI', 'CUBE PI - Initiating', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZPR', 'CUBE PI - GTX Response', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZPRU', 'CUBE PI - Unrelated Response', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZPC', 'CUBE PI - Contra', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZSI', 'AON CUBE - Initiating', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZSR', 'AON CUBE - GTX Response', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZSRU', 'AON CUBE - Unrelated Response', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZSC', 'AON CUBE Contra', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZOS', 'Single Leg Outcry', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'ZOC', 'Complex Outcry', 5, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'BA', 'BOLD Add', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ARCA', 'BR', 'BOLD Remove', 4, 'N', SYSDATE);


INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'A', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'AS', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'AB', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'AU', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'Ab', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'AQ', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'As', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'AP', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'AF', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'AC', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'R', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'RS', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'RB', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'RU', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'Rb', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'RQ', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'Rs', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'RP', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'RF', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'RC', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'X', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'XS', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'XB', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'XU', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'Xb', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'XQ', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'Xs', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'XP', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'XF', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'XC', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'C', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'CS', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'CB', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'CU', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'Cb', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'CQ', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'Cs', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'CP', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'CF', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('CBOE', 'CC', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'A', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'AS', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'AB', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'AU', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'Ab', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'AQ', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'As', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'AP', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'AF', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'AC', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'R', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'RS', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'RB', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'RU', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'Rb', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'RQ', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'Rs', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'RP', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'RF', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'RC', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'X', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'XS', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'XB', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'XU', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'Xb', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'XQ', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'Xs', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'XP', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'XF', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'XC', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'C', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'CS', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'CB', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'CU', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'Cb', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'CQ', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'Cs', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'CP', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'CF', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('C2OX', 'CC', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'A', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'AS', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'AB', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'AU', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'Ab', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'AQ', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'As', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'AP', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'AF', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'AC', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'R', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'RS', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'RB', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'RU', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'Rb', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'RQ', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'Rs', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'RP', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'RF', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'RC', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'X', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'XS', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'XB', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'XU', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'Xb', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'XQ', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'Xs', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'XP', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'XF', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'XC', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'C', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'CS', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'CB', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'CU', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'Cb', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'CQ', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'Cs', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'CP', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'CF', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('BATO', 'CC', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'A', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'AS', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'AB', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'AU', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'Ab', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'AQ', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'As', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'AP', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'AF', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'AC', 'Trade Added Liquidity', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'R', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'RS', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'RB', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'RU', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'Rb', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'RQ', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'Rs', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'RP', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'RF', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'RC', 'Trade Removed Liquidity', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'X', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'XS', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'XB', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'XU', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'Xb', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'XQ', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'Xs', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'XP', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'XF', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'XC', 'Routed', 3, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'C', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'CS', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'CB', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'CU', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'Cb', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'CQ', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'Cs', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'CP', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'CF', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('EDGO', 'CC', 'Market Opening/Re-Opening Trade', 4, 'N', SYSDATE);


INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('NSDQO', '1', 'N/A', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('NSDQO', '2', 'Executed on C2', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('NQBXO', '1', 'N/A', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('NQBXO', '2', 'Executed on C2', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('MCRY', '1', 'N/A', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('MCRY', '2', 'Executed on C2', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('GEMINI', '1', 'N/A', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('GEMINI', '2', 'Executed on C2', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ISEF', '1', 'N/A', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('ISEF', '2', 'Executed on C2', 2, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('PHLX', '1', 'N/A', 1, 'N', SYSDATE);
INSERT INTO GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
                                                         LIQUIDITY_INDICATOR_TYPE_ID,
                                                         IS_GREY, CREATE_TIME)
values ('PHLX', '2', 'Executed on C2', 2, 'N', SYSDATE);



select so.DESCRIPTION, li.DESCRIPTION,
       so.LIQUIDITY_INDICATOR_TYPE_ID, li.LIQUIDITY_INDICATOR_TYPE_ID,
       so.* from GENESIS2_QA_20100601.MRG_LIQUIDITY_INDICATOR so
join GENESIS2_QA_20100601.LIQUIDITY_INDICATOR li on li.EXCHANGE_ID = so.EXCHANGE_ID and li.TRADE_LIQUIDITY_INDICATOR = so.TRADE_LIQUIDITY_INDICATOR


select * from GENESIS2_QA_20100601.SO_LIQUIDITY_INDICATOR
where TRADE_LIQUIDITY_INDICATOR = '2'

drop table MRG_LIQUIDITY_INDICATOR;
create table MRG_LIQUIDITY_INDICATOR  as
select *
from LIQUIDITY_INDICATOR;
where rownum < 1
alter table MRG_LIQUIDITY_INDICATOR add constraint PK_MRG_LIQUIDITY_INDICATOR
         primary key (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR);


select * from MRG_LIQUIDITY_INDICATOR; -- 1511;
select * from SO_LIQUIDITY_INDICATOR; -- 368; 36 common == 1843


MERGE INTO LIQUIDITY_INDICATOR inv
USING SO_LIQUIDITY_INDICATOR shp
ON (inv.EXCHANGE_ID = shp.EXCHANGE_ID and inv.TRADE_LIQUIDITY_INDICATOR = shp.TRADE_LIQUIDITY_INDICATOR)
WHEN MATCHED THEN
    UPDATE
    SET inv.DESCRIPTION                 = shp.DESCRIPTION,
        inv.LIQUIDITY_INDICATOR_TYPE_ID = shp.LIQUIDITY_INDICATOR_TYPE_ID,
        inv.IS_GREY                     = shp.IS_GREY,
        inv.CREATE_TIME                 = shp.CREATE_TIME
WHEN NOT MATCHED THEN
    INSERT (EXCHANGE_ID, TRADE_LIQUIDITY_INDICATOR, DESCRIPTION,
            LIQUIDITY_INDICATOR_TYPE_ID,
            IS_GREY, CREATE_TIME)
    VALUES (shp.EXCHANGE_ID, shp.TRADE_LIQUIDITY_INDICATOR, shp.DESCRIPTION,
            shp.LIQUIDITY_INDICATOR_TYPE_ID,
            shp.IS_GREY, shp.CREATE_TIME);


commit

select EXCHANGE_ID, count(*) from SO_LIQUIDITY_INDICATOR
group by EXCHANGE_ID