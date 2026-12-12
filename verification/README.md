# 有限域契约验证

- 实现提交 `c7effae22e25113949230e952327039ac4404ad0`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为仅 IPv4 回环监听，单字节序号与三字节大端长度，单帧最多 1 MiB。接收异常关闭并清零句柄，完整接收后追加输出。两进程测试空消息、含零字节、131075 字节和对端截断退出。无身份认证，未证明系统调用时限或任意进程交错。
- [独立判据及枚举](model.k) 生成 810 个观察值，期望为真的有 49 个，为假的有 761 个。
- 输入边界为帧头长度 0–4、标记 1 对预期序号 0–2、高字节 0–17、中字节 0、低字节 0–2。按高低位分区独立判定合法性和精确返回值，检查输入未变。
- 契约文件 SHA-256 为 `5fb1a084fe24de040f3455af1082a0de6413204905e87f5ff7d2e8a912c226ae`。

## 结果

```text
states: 1619 generated, 810 distinct, 0 left on queue, depth 2
actions (times enabled): Done=809 Evaluate=809
VERDICT: PASS
states: 1621 generated, 811 distinct, 0 left on queue, depth 2
actions (times enabled): Done=810 Evaluate=810
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if n > 1048576` 改为 `if n >= 1048576` 后，第 729 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
