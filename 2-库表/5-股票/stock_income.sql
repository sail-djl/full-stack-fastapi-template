-- ============================================
-- Tushare Pro 利润表
-- 对应 API: income
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建利润表
-- ============================================
CREATE TABLE stock.stock_income (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS股票代码
    end_date DATE NOT NULL,
    -- 报告期（季度末日期）
    report_type VARCHAR(2) NOT NULL DEFAULT '1',
    -- 报告类型（1合并报表/2单季合并/6母公司报表等）
    -- 复合主键
    PRIMARY KEY (ts_code, end_date, report_type),
    -- 日期信息
    ann_date DATE,
    -- 公告日期
    f_ann_date DATE,
    -- 实际公告日期
    end_type VARCHAR(10),
    -- 报告期类型
    -- 公司类型
    comp_type VARCHAR(1),
    -- 公司类型(1一般工商业2银行3保险4证券)
    -- 每股收益
    basic_eps NUMERIC(12, 4),
    -- 基本每股收益
    diluted_eps NUMERIC(12, 4),
    -- 稀释每股收益
    -- 收入
    total_revenue NUMERIC(20, 2),
    -- 营业总收入
    revenue NUMERIC(20, 2),
    -- 营业收入
    int_income NUMERIC(20, 2),
    -- 利息收入
    prem_earned NUMERIC(20, 2),
    -- 已赚保费
    comm_income NUMERIC(20, 2),
    -- 手续费及佣金收入
    n_commis_income NUMERIC(20, 2),
    -- 手续费及佣金净收入
    n_oth_income NUMERIC(20, 2),
    -- 其他经营净收益
    n_oth_b_income NUMERIC(20, 2),
    -- 加:其他业务净收益
    prem_income NUMERIC(20, 2),
    -- 保险业务收入
    out_prem NUMERIC(20, 2),
    -- 减:分出保费
    une_prem_reser NUMERIC(20, 2),
    -- 提取未到期责任准备金
    reins_income NUMERIC(20, 2),
    -- 其中:分保费收入
    n_sec_tb_income NUMERIC(20, 2),
    -- 代理买卖证券业务净收入
    n_sec_uw_income NUMERIC(20, 2),
    -- 证券承销业务净收入
    n_asset_mg_income NUMERIC(20, 2),
    -- 受托客户资产管理业务净收入
    oth_b_income NUMERIC(20, 2),
    -- 其他业务收入
    fv_value_chg_gain NUMERIC(20, 2),
    -- 加:公允价值变动净收益
    invest_income NUMERIC(20, 2),
    -- 加:投资净收益
    ass_invest_income NUMERIC(20, 2),
    -- 其中:对联营和合营企业的投资收益
    forex_gain NUMERIC(20, 2),
    -- 加:汇兑净收益
    -- 成本费用
    total_cogs NUMERIC(20, 2),
    -- 营业总成本
    oper_cost NUMERIC(20, 2),
    -- 减:营业成本
    int_exp NUMERIC(20, 2),
    -- 减:利息支出
    comm_exp NUMERIC(20, 2),
    -- 减:手续费及佣金支出
    biz_tax_surchg NUMERIC(20, 2),
    -- 减:营业税金及附加
    sell_exp NUMERIC(20, 2),
    -- 减:销售费用
    admin_exp NUMERIC(20, 2),
    -- 减:管理费用
    fin_exp NUMERIC(20, 2),
    -- 减:财务费用
    assets_impair_loss NUMERIC(20, 2),
    -- 减:资产减值损失
    prem_refund NUMERIC(20, 2),
    -- 退保金
    compens_payout NUMERIC(20, 2),
    -- 赔付总支出
    reser_insur_liab NUMERIC(20, 2),
    -- 提取保险责任准备金
    div_payt NUMERIC(20, 2),
    -- 保户红利支出
    reins_exp NUMERIC(20, 2),
    -- 分保费用
    oper_exp NUMERIC(20, 2),
    -- 营业支出
    compens_payout_refu NUMERIC(20, 2),
    -- 减:摊回赔付支出
    insur_reser_refu NUMERIC(20, 2),
    -- 减:摊回保险责任准备金
    reins_cost_refund NUMERIC(20, 2),
    -- 减:摊回分保费用
    other_bus_cost NUMERIC(20, 2),
    -- 其他业务成本
    -- 利润
    operate_profit NUMERIC(20, 2),
    -- 营业利润
    non_oper_income NUMERIC(20, 2),
    -- 加:营业外收入
    non_oper_exp NUMERIC(20, 2),
    -- 减:营业外支出
    nca_disploss NUMERIC(20, 2),
    -- 其中:减:非流动资产处置净损失
    total_profit NUMERIC(20, 2),
    -- 利润总额
    income_tax NUMERIC(20, 2),
    -- 所得税费用
    n_income NUMERIC(20, 2),
    -- 净利润(含少数股东损益)
    n_income_attr_p NUMERIC(20, 2),
    -- 净利润(不含少数股东损益)
    minority_gain NUMERIC(20, 2),
    -- 少数股东损益
    -- 综合收益
    oth_compr_income NUMERIC(20, 2),
    -- 其他综合收益
    t_compr_income NUMERIC(20, 2),
    -- 综合收益总额
    compr_inc_attr_p NUMERIC(20, 2),
    -- 归属于母公司(或股东)的综合收益总额
    compr_inc_attr_m_s NUMERIC(20, 2),
    -- 归属于少数股东的综合收益总额
    -- 其他指标
    ebit NUMERIC(20, 2),
    -- 息税前利润
    ebitda NUMERIC(20, 2),
    -- 息税折旧摊销前利润
    insurance_exp NUMERIC(20, 2),
    -- 保险业务支出
    undist_profit NUMERIC(20, 2),
    -- 年初未分配利润
    distable_profit NUMERIC(20, 2),
    -- 可分配利润
    rd_exp NUMERIC(20, 2),
    -- 研发费用
    fin_exp_int_exp NUMERIC(20, 2),
    -- 财务费用:利息费用
    fin_exp_int_inc NUMERIC(20, 2),
    -- 财务费用:利息收入
    transfer_surplus_rese NUMERIC(20, 2),
    -- 盈余公积转入
    transfer_housing_imprest NUMERIC(20, 2),
    -- 住房周转金转入
    transfer_oth NUMERIC(20, 2),
    -- 其他转入
    adj_lossgain NUMERIC(20, 2),
    -- 调整以前年度损益
    withdra_legal_surplus NUMERIC(20, 2),
    -- 提取法定盈余公积
    withdra_legal_pubfund NUMERIC(20, 2),
    -- 提取法定公益金
    withdra_biz_devfund NUMERIC(20, 2),
    -- 提取企业发展基金
    withdra_rese_fund NUMERIC(20, 2),
    -- 提取储备基金
    withdra_oth_ersu NUMERIC(20, 2),
    -- 提取任意盈余公积金
    workers_welfare NUMERIC(20, 2),
    -- 职工奖金福利
    distr_profit_shrhder NUMERIC(20, 2),
    -- 可供股东分配的利润
    prfshare_payable_dvd NUMERIC(20, 2),
    -- 应付优先股股利
    comshare_payable_dvd NUMERIC(20, 2),
    -- 应付普通股股利
    capit_comstock_div NUMERIC(20, 2),
    -- 转作股本的普通股股利
    -- 新增字段（可选）
    net_after_nr_lp_correct NUMERIC(20, 2),
    -- 扣除非经常性损益后的净利润（更正前）
    credit_impa_loss NUMERIC(20, 2),
    -- 信用减值损失
    net_expo_hedging_benefits NUMERIC(20, 2),
    -- 净敞口套期收益
    oth_impair_loss_assets NUMERIC(20, 2),
    -- 其他资产减值损失
    total_opcost NUMERIC(20, 2),
    -- 营业总成本（二）
    amodcost_fin_assets NUMERIC(20, 2),
    -- 以摊余成本计量的金融资产终止确认收益
    oth_income NUMERIC(20, 2),
    -- 其他收益
    asset_disp_income NUMERIC(20, 2),
    -- 资产处置收益
    continued_net_profit NUMERIC(20, 2),
    -- 持续经营净利润
    end_net_profit NUMERIC(20, 2),
    -- 终止经营净利润
    update_flag VARCHAR(10),
    -- 更新标识
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 创建时间
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE stock.stock_income IS '利润表 - 对应 Tushare Pro income 接口';
COMMENT ON COLUMN stock.stock_income.ts_code IS 'TS股票代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.stock_income.end_date IS '报告期（季度末日期，如20171231年报、20170630半年报）';
COMMENT ON COLUMN stock.stock_income.report_type IS '报告类型：1-合并报表/2-单季合并/6-母公司报表等';
COMMENT ON COLUMN stock.stock_income.ann_date IS '公告日期';
COMMENT ON COLUMN stock.stock_income.f_ann_date IS '实际公告日期';
COMMENT ON COLUMN stock.stock_income.comp_type IS '公司类型：1-一般工商业/2-银行/3-保险/4-证券';
COMMENT ON COLUMN stock.stock_income.basic_eps IS '基本每股收益';
COMMENT ON COLUMN stock.stock_income.diluted_eps IS '稀释每股收益';
COMMENT ON COLUMN stock.stock_income.total_revenue IS '营业总收入';
COMMENT ON COLUMN stock.stock_income.revenue IS '营业收入';
COMMENT ON COLUMN stock.stock_income.operate_profit IS '营业利润';
COMMENT ON COLUMN stock.stock_income.total_profit IS '利润总额';
COMMENT ON COLUMN stock.stock_income.n_income IS '净利润(含少数股东损益)';
COMMENT ON COLUMN stock.stock_income.n_income_attr_p IS '净利润(不含少数股东损益)';
-- ============================================
-- 3. 索引设计
-- ============================================
CREATE INDEX idx_stock_income_ts_code ON stock.stock_income(ts_code);
CREATE INDEX idx_stock_income_end_date ON stock.stock_income(end_date);
CREATE INDEX idx_stock_income_ts_code_end_date ON stock.stock_income(ts_code, end_date);
CREATE INDEX idx_stock_income_report_type ON stock.stock_income(report_type);
-- ============================================
-- 4. 使用示例查询
-- ============================================
/*
 -- 查询特定股票的最新年报
 SELECT end_date, total_revenue, operate_profit, n_income, basic_eps
 FROM stock.stock_income
 WHERE ts_code = '000001.SZ'
 AND report_type = '1'
 AND end_date::text LIKE '%1231'
 ORDER BY end_date DESC
 LIMIT 5;
 
 -- 查询特定报告期的所有股票利润数据
 SELECT ts_code, total_revenue, operate_profit, n_income
 FROM stock.stock_income
 WHERE end_date = '2023-12-31'
 AND report_type = '1'
 ORDER BY n_income DESC
 LIMIT 100;
 */

