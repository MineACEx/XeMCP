v1.0.2
## 简体中文

- 连接诊断新增 HTTP 429 说明：区分普通限流、配对频率限制（-32017）与月度额度耗尽（-32029），明确不要立即重试或并发补发，按等待退避或次月重置处理。
- Skill 版本更新至 v1.0.2。

## English

- Added HTTP 429 diagnostics to connection troubleshooting: distinguishes rate limits, pairing rate caps (-32017) and monthly quota exhaustion (-32029), with backoff and no-retry/no-bypass guidance.
- Bumped the skill release to v1.0.2.

<!-- xe:3:003fbdd0bb5ff0249dcdc986fdf356e5154d576eedf46fe2bc5f3b407e5ef1f7:pz51Eblf1htkssAKDh64eDcpPFtthLAr52jQVqJiD643+++VWtF2y3MMN+1j8gq1XLNI1e1EC2Px4u/WC3YLuGWeeGwmuIKRph/qF9V03yaa1tkCpdPbyKyite6boSCJ7LPQtVb6jGwWnL0pcSQ3QqyxAtx0JmQzlgyXOdtFgTPcS7fV2b9pM6/MsdXRLu9llFyqSm6+wkTgzyHV7G8DvZXNTzse+5yYcnjM0jD6u2XDIP5+05+wgxhl3XTXJB9y+510lFbzKHoqZ52ygwdlnILdsjKLtnkU0n03FQ2EIdDxSbuHEyHTwBneAx5jjswiI6ieSjMtfyYpShAYDA4qBg== -->
