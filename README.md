# k-ipc-local

K1101 · 本地服务端点 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

仅 IPv4 回环监听，单字节序号与三字节大端长度，单帧最多 1 MiB。接收异常关闭并清零句柄，完整接收后追加输出。两进程测试空消息、含零字节、131075 字节和对端截断退出。无身份认证，未证明系统调用时限或任意进程交错。

## 使用与验证

在消费项目运行 `k add kense-labs/k-ipc-local` 和 `k lock`，然后在源码中使用 `import ipc_local;`。

[实现](ipc_local.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

帧头长度 0–4、标记 1 对预期序号 0–2、高字节 0–17、中字节 0、低字节 0–2。按高低位分区独立判定合法性和精确返回值，检查输入未变。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
