# YLK-ZS 销售订单报表 SQL

## 说明

`ylk_zs_sales_order_report_last_month.sql` 用于在 **YLK-ZS** 数据库（金蝶云星空）中查询最近一个月内的销售订单数据。

报表包含两部分：

1. **明细报表**：订单行级别，含客户、物料、数量、金额、发货/出库执行情况
2. **汇总报表**：按客户汇总订单笔数、数量与金额

默认时间范围为最近 30 天，可在脚本顶部修改 `@StartDate` 和 `@EndDate`。

## 执行方式

### SSMS

1. 连接到 SQL Server 实例
2. 打开 `ylk_zs_sales_order_report_last_month.sql`
3. 执行脚本

### sqlcmd

```bash
sqlcmd -S <服务器地址> -d YLK-ZS -U <用户名> -P <密码> -i sql/ylk_zs_sales_order_report_last_month.sql -o report.txt
```

## 注意事项

- 表结构以金蝶云星空标准库为准；若二开或版本不同，字段名可能需微调
- 建议在只读账号下执行，避免直接修改业务库
- 若需按自然月统计，可将 `@StartDate` 设为 `DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)`，`@EndDate` 设为当月第一天
