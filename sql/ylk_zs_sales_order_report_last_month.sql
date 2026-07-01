/*
 * YLK-ZS 数据库 - 一个月内销售订单报表
 * 适用系统：金蝶云星空 (Kingdee Cloud)
 *
 * 使用方式（SQL Server Management Studio 或 sqlcmd）：
 *   USE [YLK-ZS];
 *   GO
 *   -- 执行下方查询
 *
 * 时间范围：最近 30 个自然日（含今天），可按需修改 @StartDate / @EndDate
 */

USE [YLK-ZS];
GO

DECLARE @EndDate   DATE = CAST(GETDATE() AS DATE);
DECLARE @StartDate DATE = DATEADD(DAY, -30, @EndDate);

/* ============================================================
   1. 销售订单明细报表（按行展示订单分录）
   ============================================================ */
SELECT
    o.FBILLNO                                          AS [单据编号],
    CASE o.FDOCUMENTSTATUS
        WHEN 'A' THEN N'创建'
        WHEN 'B' THEN N'审核中'
        WHEN 'Z' THEN N'暂存'
        WHEN 'C' THEN N'已审核'
        WHEN 'D' THEN N'重新审核'
        ELSE o.FDOCUMENTSTATUS
    END                                                AS [单据状态],
    CASE o.FCLOSESTATUS
        WHEN 'A' THEN N'未关闭'
        WHEN 'B' THEN N'关闭'
        ELSE o.FCLOSESTATUS
    END                                                AS [关闭状态],
    o.FDATE                                            AS [订单日期],
  orgl.FNAME                                           AS [销售组织],
    deptl.FNAME                                        AS [销售部门],
    cust.FNUMBER                                       AS [客户编码],
    custl.FNAME                                        AS [客户名称],
    mat.FNUMBER                                        AS [物料编码],
    matl.FNAME                                         AS [物料名称],
    e.FSEQ                                             AS [行号],
    e.FQTY                                             AS [销售数量],
    e.FUNITID                                          AS [单位内码],
    ef.FPRICE                                          AS [单价],
    ef.FTAXPRICE                                       AS [含税单价],
    ef.FTAXRATE                                        AS [税率],
    ef.FAMOUNT                                         AS [金额],
    ef.FTAXAMOUNT                                      AS [税额],
    ef.FALLAMOUNT                                      AS [价税合计],
    ef.FALLAMOUNT_LC                                   AS [价税合计_本位币],
    er.FDeliQty                                        AS [累计发货通知数量],
    er.FStockOutQty                                    AS [累计出库数量],
    er.FReturnQty                                      AS [累计退货数量],
    o.FNOTE                                            AS [备注]
FROM T_SAL_ORDER o
INNER JOIN T_SAL_ORDERENTRY e
    ON o.FID = e.FID
LEFT JOIN T_SAL_ORDERENTRY_F ef
    ON e.FENTRYID = ef.FENTRYID
LEFT JOIN T_SAL_ORDERENTRY_R er
    ON e.FENTRYID = er.FENTRYID
LEFT JOIN T_BD_CUSTOMER cust
    ON o.FCUSTID = cust.FCUSTID
LEFT JOIN T_BD_CUSTOMER_L custl
    ON cust.FCUSTID = custl.FCUSTID AND custl.FLOCALEID = 2052
LEFT JOIN T_BD_MATERIAL mat
    ON e.FMATERIALID = mat.FMATERIALID
LEFT JOIN T_BD_MATERIAL_L matl
    ON mat.FMATERIALID = matl.FMATERIALID AND matl.FLOCALEID = 2052
LEFT JOIN T_ORG_ORGANIZATIONS org
    ON o.FSALEORGID = org.FORGID
LEFT JOIN T_ORG_ORGANIZATIONS_L orgl
    ON org.FORGID = orgl.FORGID AND orgl.FLOCALEID = 2052
LEFT JOIN T_BD_DEPARTMENT dept
    ON o.FSALEDEPTID = dept.FDEPTID
LEFT JOIN T_BD_DEPARTMENT_L deptl
    ON dept.FDEPTID = deptl.FDEPTID AND deptl.FLOCALEID = 2052
WHERE o.FDATE >= @StartDate
  AND o.FDATE <  DATEADD(DAY, 1, @EndDate)
  AND o.FDOCUMENTSTATUS <> 'Z'   -- 排除暂存
ORDER BY o.FDATE DESC, o.FBILLNO, e.FSEQ;


/* ============================================================
   2. 销售订单汇总报表（按客户汇总）
   ============================================================ */
SELECT
    cust.FNUMBER                                       AS [客户编码],
    custl.FNAME                                        AS [客户名称],
    COUNT(DISTINCT o.FID)                              AS [订单笔数],
    SUM(e.FQTY)                                        AS [销售总数量],
    SUM(ef.FALLAMOUNT)                                 AS [价税合计],
    SUM(ef.FALLAMOUNT_LC)                              AS [价税合计_本位币],
    MIN(o.FDATE)                                       AS [最早订单日期],
    MAX(o.FDATE)                                       AS [最晚订单日期]
FROM T_SAL_ORDER o
INNER JOIN T_SAL_ORDERENTRY e
    ON o.FID = e.FID
LEFT JOIN T_SAL_ORDERENTRY_F ef
    ON e.FENTRYID = ef.FENTRYID
LEFT JOIN T_BD_CUSTOMER cust
    ON o.FCUSTID = cust.FCUSTID
LEFT JOIN T_BD_CUSTOMER_L custl
    ON cust.FCUSTID = custl.FCUSTID AND custl.FLOCALEID = 2052
WHERE o.FDATE >= @StartDate
  AND o.FDATE <  DATEADD(DAY, 1, @EndDate)
  AND o.FDOCUMENTSTATUS = 'C'      -- 仅已审核
GROUP BY cust.FNUMBER, custl.FNAME
ORDER BY SUM(ef.FALLAMOUNT_LC) DESC;
