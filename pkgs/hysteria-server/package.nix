{ hysteria }:
# Hysteria 的 trafficLogger 记录不含连接源 IP，补丁补充 source_ip 供
# hysteria-exporter 按客户端来源做 GeoIP 统计；无对应上游 issue。
hysteria.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./source-ip.patch ];
})
