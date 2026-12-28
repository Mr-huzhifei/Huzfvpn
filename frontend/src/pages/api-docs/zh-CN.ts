import type { ApiDocTranslations } from './localize';

export const zhCNApiDocTranslations: ApiDocTranslations = {
  infoTitle: 'Huzf 面板 API',
  infoDescription:
    'Huzf 面板的程序化接口。可通过登录获取会话 Cookie，或使用“设置 → 安全 → API 令牌”创建的限定范围令牌（Bearer）进行认证。令牌权限由管理员、监控、节点同步或节点管理员范围限制；管理员令牌应与面板密码同等保护。',
  tagNames: {
    Authentication: '身份验证',
    Inbounds: '入站',
    Server: '服务器',
    Clients: '客户端',
    Nodes: '节点',
    Hosts: '主机',
    'REALITY watch': 'REALITY 监控',
    Backup: '备份',
    MCP: 'MCP',
    Settings: '设置',
    'API Tokens': 'API 令牌',
    'Xray Settings': 'Xray 设置',
    'Subscription Balancers': '订阅负载均衡器',
    'Subscription Server': '订阅服务器',
    WebSocket: 'WebSocket',
  },
  tagDescriptions: {
    Authentication:
      '支持两种认证方式：界面会话使用登录接口设置的 Cookie；程序化客户端（机器人、脚本、远程面板）使用“设置 → 安全 → API 令牌”中的 Bearer 令牌。两种方式均适用于 /panel/api/* 下的所有端点。',
    Inbounds:
      '管理入站配置及其客户端。所有端点位于 /panel/api/inbounds 下，需要已登录会话或 Bearer 令牌。仅当请求来自已配置的受信代理时，生成链接的端点才会信任转发请求头。',
    Server:
      '系统状态、日志读取、证书生成、Xray 二进制管理以及备份和恢复。端点均位于 /panel/api/server 下。',
    Clients:
      '将客户端作为独立实体管理，并可关联到一个或多个入站。单个客户端记录会驱动其所属每个入站的 settings.clients 项。端点位于 /panel/api/clients 下。',
    Nodes: '管理作为中心面板节点的远程 Huzf 面板。端点均位于 /panel/api/nodes 下。',
    Hosts:
      '管理每个入站的主机覆盖设置。每个启用的主机会生成一个额外的订阅链接或代理，并使用独立的地址、端口和 TLS 设置，取代旧版 externalProxy 数组。端点均位于 /panel/api/hosts 下。',
    'REALITY watch':
      '管理每个 REALITY 入站的备用目标。面板每 10 分钟从此服务器检查受监控目标；连续 3 次检查失败后，启用了自动切换的入站会切换至首个通过相同检查及真实 REALITY 连接测试的备用目标。节点入站以及本机或局域网目标不会被检查。',
    Backup: '与已配置的 Telegram bot 交互的操作。',
    MCP: '供 AI 代理（Claude、Cursor、VS Code）使用的 Model Context Protocol 端点。MCP 客户端应使用管理员 Bearer 令牌连接此 URL；受限令牌范围会被拒绝。',
    Settings:
      '管理面板配置和用户凭据。所有端点位于 /panel/api/setting 下，需要已登录会话或 Bearer 令牌。',
    'API Tokens':
      '管理用于程序化认证的带范围 Bearer 令牌。admin 拥有完整面板 API 权限；monitor 只能读取状态和指标；node-sync 可管理节点配置但不能更新面板；node-admin 在 node-sync 权限基础上可启动面板更新。令牌可设置过期时间，存储时使用 SHA-256 哈希；明文仅在创建时返回一次。',
    'Xray Settings':
      '管理 Xray 配置模板、outbound、Warp/Nord/PIA 集成及配置测试。端点均位于 /panel/api/xray 下。',
    'Subscription Balancers':
      '为 JSON 订阅管理客户端侧负载均衡器：每个启用的负载均衡器会生成一个额外配置文档，其成员为所选入站的代理 outbound（routing.balancers + burstObservatory）。可在“设置 → 订阅负载均衡器”中管理。',
    'Subscription Server':
      '独立的 HTTP/HTTPS 服务器，用于向客户端提供代理订阅链接（标准格式、JSON 和 Clash）。服务器使用独立端口（默认 2096），并在“设置 → 订阅”中配置。新面板会为每种格式生成随机路径前缀，所有路径均可配置。每个订阅端点都会设置响应头，供客户端读取流量和到期信息。',
    WebSocket:
      '通过 WebSocket 实时推送状态更新。连接至 <code>ws://&lt;panel&gt;/ws</code> 一次即可接收 JSON 消息流，无需轮询。需要已认证的会话 Cookie（不支持 Bearer token 认证）。每条消息都包含用于标识负载结构的 <code>type</code> 字段。',
  },
  commonDescriptions: {
    '0 stops refreshing the detected public IP after the first success.':
      '首次成功检测到公网 IP 后，设为 0 可停止刷新。',
    'Happ client customization settings (app-management / routing / UX).':
      'Happ 客户端自定义设置（应用管理、路由和用户体验）。',
    'Incy client customization settings (app-management). A "" value omits\nthe header so the subscriber\'s own app setting is left alone.':
      'Incy 客户端自定义设置（应用管理）。值为空字符串时会省略此请求头，不影响订阅者自己的应用设置。',
    "AmneziaWGLogs is what the overview's AmneziaWG log view renders: the live\nper-peer activity of every running embedded interface, plus the panel's\nown recent AmneziaWG lifecycle log lines that explain a peer being absent\nfrom Peers at all.":
      'AmneziaWGLogs 是概览页 AmneziaWG 日志视图的数据：包含每个运行中嵌入式接口的实时 peer 活动，以及面板近期记录的 AmneziaWG 生命周期日志，用于说明 peer 未出现在 Peers 列表中的原因。',
    'SHA-256 hash; the plaintext is shown only once at creation':
      'SHA-256 哈希；明文仅在创建时显示一次。',
    'Blocker is one unmet requirement.': 'Blocker 表示一项尚未满足的要求。',
    'BulkAdjustResult reports changed clients and per-client skip reasons.\nExternalLinks contains row counts only for append requests.':
      'BulkAdjustResult 汇报已更改的客户端及逐客户端跳过原因。ExternalLinks 仅在追加请求时包含记录数量。',
    'BulkAttachResult reports the outcome of a bulk attach across target inbounds.':
      'BulkAttachResult 汇报向目标入站批量关联客户端的结果。',
    'BulkCreateResult mirrors BulkAdjustResult for the create flow.':
      'BulkCreateResult 是创建流程对应的 BulkAdjustResult 结果结构。',
    'BulkDeleteResult mirrors BulkAdjustResult: total deleted plus per-email\nskip reasons when an email could not be processed.':
      'BulkDeleteResult 与 BulkAdjustResult 类似：汇报删除总数，以及无法处理时逐邮箱列出的跳过原因。',
    'BulkDetachResult reports the outcome of a bulk detach across target inbounds.':
      'BulkDetachResult 汇报从目标入站批量解除关联的结果。',
    'Client represents a client configuration for Xray inbounds with traffic limits and settings.':
      'Client 表示 Xray 入站的客户端配置，包含流量限制和相关设置。',
    'AllowedIPsByInbound optionally overrides AllowedIPs on a per-inbound\nbasis, keyed by inbound id. Lets one identity attached to both\nWireGuard and AmneziaWG carry two genuinely different addresses in a\nsingle Create/Update call instead of the shared AllowedIPs field\nbeing broadcast to every attached tunnel inbound. Absent/unset for a\ngiven inbound id falls back to the shared AllowedIPs exactly as\nbefore -- fully backward compatible for callers that never set this.':
      'AllowedIPsByInbound 可按入站 ID 指定 AllowedIPs 覆盖值。这样，同一身份同时关联 WireGuard 和 AmneziaWG 时，可在一次创建或更新请求中使用不同地址，而不必将共享的 AllowedIPs 广播到所有隧道入站。某入站未设置此字段时，仍回退使用共享 AllowedIPs；未使用此字段的调用方完全向后兼容。',
    'Auth password (Hysteria)': '认证密码（Hysteria）。',
    'ClientHostRuleIds binds the client to these host rules, one link each; nil preserves, empty\nclears, and bindings with no usable host leave that inbound out of the subscription.':
      'ClientHostRuleIds 将客户端绑定到这些主机规则，每条规则对应一个链接；nil 表示保留，空列表表示清除。若绑定项没有可用主机，则该入站不会出现在订阅中。',
    'Client comment': '客户端备注。',
    'Creation timestamp': '创建时间戳。',
    'Client email identifier': '客户端邮箱标识符。',
    'Whether the client is enabled': '客户端是否已启用。',
    'Expiration timestamp': '到期时间戳。',
    'Flow control (XTLS)': 'Flow 控制（XTLS）。',
    'AmneziaWG port-forwarding spec, e.g. "80,443,8000-8100"; "" withdraws the forwards, omit to keep them':
      'AmneziaWG 端口转发规则，例如 "80,443,8000-8100"；传入 "" 可撤销转发，省略则保留现有转发。',
    'Logical grouping label': '逻辑分组标签。',
    'Unique client identifier': '客户端唯一标识符。',
    'Numeric values or AmneziaWG ranges; 0 disables, omission preserves.':
      '可为数值或 AmneziaWG 范围；0 表示禁用，省略则保留原值。',
    'IP limit for this client': '此客户端的 IP 数量限制。',
    'Client password': '客户端密码。',
    'Reset period in days': '重置周期（天）。',
    'Calendar renewal day 1-31, 0 disables monthly renewal':
      '日历续期日期为 1–31；0 表示禁用每月续期。',
    'Max auto-renew count, 0 = unlimited': '自动续期次数上限；0 表示不限制。',
    'Calendar weekday 1-7 (Mon-Sun), 0 disables weekly renewal':
      '日历星期为 1–7（星期一至星期日）；0 表示禁用每周续期。',
    'VLESS simple reverse proxy settings': 'VLESS 简易反向代理设置。',
    'Security method (e.g., "auto", "aes-128-gcm")': '安全加密方式（例如 "auto"、"aes-128-gcm"）。',
    'Subscription identifier': '订阅标识符。',
    'Telegram user ID for notifications': '用于通知的 Telegram 用户 ID。',
    'Total traffic limit in GB': '总流量上限（GB）。',
    "Per-client traffic reset cycle, independent of the inbound's own (#5497).":
      '客户端独立的流量重置周期，不受入站自身周期影响（#5497）。',
    'Last update timestamp': '最后更新时间戳。',
    "ClientChangeLog records one metadata change to a client: one row per\nchanged field, newest read first in the client's usage history.":
      'ClientChangeLog 记录客户端元数据变更：每个变更字段一条记录，并在客户端用量历史中按时间倒序显示。',
    'panel | tgbot | auto-renew': 'panel（面板）| tgbot（Telegram bot）| auto-renew（自动续期）。',
    "ClientNodeUsage is one node's counters for a client since its last reset.":
      'ClientNodeUsage 表示自上次重置以来，某节点上该客户端的流量计数。',
    'ClientPageResponse is the shape returned by ListPaged. `Total` is the\nrow count in the DB; `Filtered` is the count after Search/Filter/Protocol\nwere applied, before pagination. The page contains at most PageSize items.\nSummary is computed across the full DB row set so dashboard counters\non the clients page stay stable as the user paginates/filters.':
      'ClientPageResponse 是 ListPaged 返回的数据结构。`Total` 为数据库记录总数；`Filtered` 为应用 Search、Filter、Protocol 筛选后、分页前的记录数。每页最多包含 PageSize 项。Summary 基于完整数据库记录集计算，因此客户端页的仪表盘计数不会随分页或筛选变化。',
    'Numeric values or AmneziaWG ranges.': '可为数值或 AmneziaWG 范围。',
    'ClientSlim is the row-shape used by the clients page. It drops fields the\ntable never reads (UUID, password, auth, flow, security, reverse, tgId)\nso the list payload stays compact even when the panel manages thousands\nof clients. Modals that need the full record still call /get/:email.':
      'ClientSlim 是客户端页面使用的行数据结构，省略表格不会读取的字段（UUID、password、auth、flow、security、reverse、tgId），使面板管理数千个客户端时列表响应仍保持精简。需要完整记录的对话框仍会调用 /get/:email。',
    'ClientTraffic represents traffic statistics and limits for a specific client.\nIt tracks upload/download usage, expiry times, and online status for inbound clients.':
      'ClientTraffic 表示特定客户端的流量统计和限制，跟踪入站客户端的上传/下载用量、到期时间和在线状态。',
    'ResetCount is how many have fired, so a prepaid plan stops on its own.':
      'ResetCount 表示已触发的重置次数，可让预付费套餐在达到次数后自动停止。',
    'ResetDay renews on that day of each calendar month instead of every\nReset days; 0 disables monthly renewal.':
      'ResetDay 表示每个日历月的该日期续期，而不是每隔 Reset 天续期；0 表示禁用每月续期。',
    'ResetMax caps how many times auto-renew may fire; 0 means no cap.':
      'ResetMax 限制自动续期次数；0 表示不设上限。',
    'ResetWeekday renews weekly at panel-local midnight: 1 Monday through 7 Sunday.':
      'ResetWeekday 表示每周在面板本地时间午夜续期：1 为星期一，7 为星期日。',
    'ClientTrafficWindow is one closed traffic window of a client: usage zeroed at a\nreset or an auto-renewal; lifetime = SUM(rows) + live counters.':
      'ClientTrafficWindow 表示客户端已结束的一个流量周期：在重置或自动续期时用量清零；累计用量 = SUM(记录) + 当前计数。',
    'reset | renew | earlier': 'reset（重置）| renew（续期）| earlier（更早）。',
    "ClientUsageHistory is what the client editor's history button shows.":
      'ClientUsageHistory 是客户端编辑器中“历史记录”按钮显示的数据。',
    'ClientsSummary collects per-bucket counts plus the matching email lists so\nthe clients page can render the dashboard stat cards and their hover\npopovers without shipping the full client array. The counters are exact;\nthe lists stop at clientSummaryEmailCap entries and only back the popovers.':
      'ClientsSummary 汇总各状态类别的计数及对应邮箱列表，让客户端页面无需传输完整客户端数组即可显示统计卡片和悬浮详情。计数准确；邮箱列表最多包含 clientSummaryEmailCap 项，仅用于悬浮详情。',
    "ExternalLinkInput is one row from the client form's Links tab.":
      'ExternalLinkInput 表示客户端表单“链接”选项卡中的一条记录。',
    "FallbackParentInfo carries everything the frontend needs to rewrite a\nchild inbound's client link: where to connect (the master's address\nand port) and which path matched on the master's fallbacks array.\nThe frontend already has the master inbound in its dbInbounds list,\nso we only ship identifiers + the match path here.":
      'FallbackParentInfo 提供前端重写子入站客户端链接所需的信息：连接地址（主入站地址和端口），以及主入站 fallbacks 列表中匹配的路径。前端已在 dbInbounds 列表中拥有主入站数据，因此这里只传递标识符和匹配路径。',
    'GeoCategory is one code inside a database, such as geosite\'s "google".':
      'GeoCategory 是数据库中的一个类别代码，例如 geosite 中的 "google"。',
    'GeoCategoryPage is one page of categories plus the unpaged total.':
      'GeoCategoryPage 包含一页类别及未分页的总数。',
    'GeoEntry is a single rule inside a category: a domain rule for geosite\ndatabases, a CIDR for geoip ones.':
      'GeoEntry 是类别中的一条规则：geosite 数据库中为域名规则，geoip 数据库中为 CIDR。',
    'GeoEntryPage is one page of category entries plus the unpaged total.':
      'GeoEntryPage 包含类别条目的一页数据及未分页的总数。',
    'GeoFile describes one .dat database found in the asset directory.':
      'GeoFile 描述资源目录中的一个 .dat 数据库文件。',
    'GeodataTokenIssue reports a routing token the running core would reject,\nor would silently match nothing against.':
      'GeodataTokenIssue 报告运行中的 core 会拒绝或静默匹配不到任何内容的路由 token。',
    'HistoryOfSeeders tracks which database seeders have been executed to prevent re-running.':
      'HistoryOfSeeders 记录已执行的数据库 seeder，避免重复运行。',
    "FinalMask is a JSON object of xray finalmask masks (tcp/udp/quicParams),\nmerged into this host's JSON-subscription stream. Empty = no override.":
      'FinalMask 是包含 Xray finalmask 掩码（tcp/udp/quicParams）的 JSON 对象，会合并到此主机的 JSON 订阅流中。空值表示不覆盖。',
    "Single VLESS route value (0-65535) baked into the subscription UUID's 3rd\ngroup (bytes 6-7), which xray reads via net.PortFromBytes(id[6:8]). Empty = none.":
      '单个 VLESS 路由值（0–65535），编码在订阅 UUID 的第 3 组（字节 6–7）中，供 Xray 通过 net.PortFromBytes(id[6:8]) 读取。空值表示无路由值。',
    'HwidSlotStatus is the aggregate device-slot view exposed to subscribers:\ncounters only, no hwid value or hash, no email, no device metadata.':
      'HwidSlotStatus 是向订阅者公开的设备名额汇总视图：仅包含计数，不包含 HWID 值或哈希、邮箱及设备元数据。',
    'Inbound represents an Xray inbound configuration with traffic statistics and settings.':
      'Inbound 表示 Xray 入站配置，包含流量统计和设置。',
    'Client traffic statistics': '客户端流量统计。',
    'Download traffic in bytes': '下载流量（字节）。',
    'Whether the inbound is enabled': '入站是否已启用。',
    'Whether to omit this inbound from subscription output while keeping it operational':
      '是否在保持入站运行的同时，将其从订阅输出中排除。',
    "FallbackParent is populated by the API layer when this inbound is\nattached as a fallback child of a VLESS/Trojan TCP-TLS master.\nThe frontend uses it to rewrite client-share links so they advertise\nthe master's externally reachable endpoint instead of the child's\nloopback listen. Not persisted.":
      '当此入站作为 VLESS/Trojan TCP-TLS 主入站的 fallback 子入站关联时，API 层会填充 FallbackParent。前端据此重写客户端分享链接，使用外部可访问的主入站端点，而不是子入站的回环监听地址。此字段不会持久化。',
    'Unique identifier': '唯一标识符。',
    'Last traffic reset timestamp': '上次流量重置时间戳。',
    'Xray configuration fields': 'Xray 配置字段。',
    "OriginNodeGuid is the panelGuid of the node that physically hosts this\ninbound, propagated up across hops (#4983). Empty for an inbound that\nlives on this panel's own xray; set to the originating node's GUID when\nthe inbound was synced from a node (kept as-is across further hops). Lets\nthe master attribute a deeply nested inbound to the real node instead of\nthe intermediate one it was fetched through.":
      'OriginNodeGuid 是实际托管此入站的节点 panelGuid，并会跨节点链路向上传递（#4983）。本面板自己的 Xray 入站此值为空；从节点同步的入站会设置为源节点 GUID，并在后续转发中保持不变。主面板据此将深层嵌套入站归属到真实节点，而非获取它所经过的中间节点。',
    'Older snapshots omit this field.\nKeep client usage during scheduled inbound resets':
      '旧版快照可能省略此字段。计划重置入站时保留客户端用量。',
    'Human-readable remark': '便于阅读的备注。',
    "Sort order of this inbound's links in subscription output only (lower first; negatives allowed; 0/omitted → 1; ties by id)":
      '仅用于订阅输出中此入站链接的排序（数值较小者在前；允许负数；0 或省略时按 1 处理；相同时按 ID 排序）。',
    'Total traffic limit in bytes': '总流量上限（字节）。',
    'Traffic reset schedule': '流量重置计划。',
    'Day of month for monthly traffic resets': '每月流量重置日期。',
    'Upload traffic in bytes': '上传流量（字节）。',
    'InboundClientIps stores IP addresses associated with inbound clients for access control.':
      'InboundClientIps 存储与入站客户端关联的 IP 地址，用于访问控制。',
    'AwgServer carries the full AmneziaWG server block (keys, subnet,\nobfuscation params) so the clients page can render a downloadable\nper-client .conf without a second round trip.':
      'AwgServer 包含完整的 AmneziaWG server 配置块（密钥、子网、混淆参数），使客户端页面无需再次请求即可生成可下载的逐客户端 .conf 文件。',
    "Share-host resolution inputs, mirroring the subscription's\nresolveInboundAddress so the clients page renders a node-managed WireGuard\nEndpoint that points at the node, not the master panel. NodeAddress is the\nhosting node's externally reachable address (empty for this panel's own\ninbounds); Listen and ShareAddrStrategy/ShareAddr feed the same\nnode→listen→custom fallback the share/QR links already use.":
      '主机分享地址解析所需的输入，与订阅中的 resolveInboundAddress 对应，使客户端页面生成的节点托管 WireGuard Endpoint 指向节点而非主面板。NodeAddress 是托管节点的外部可访问地址（本面板自己的入站为空）；Listen 和 ShareAddrStrategy/ShareAddr 使用分享链接及二维码相同的 node→listen→custom 回退规则。',
    "Hosting node; nil for this panel's own inbounds. Lets the clients\npage map a node filter onto inbound IDs (#4997).":
      '托管此入站的节点；本面板自己的入站为 nil。客户端页面据此将节点筛选映射到入站 ID（#4997）。',
    "WgClientAllowedIPs is the exported .conf's [Peer] AllowedIPs (#7343).":
      'WgClientAllowedIPs 是导出 .conf 文件中 [Peer] 的 AllowedIPs（#7343）。',
    "Node represents a remote 3x-ui-compatible panel registered with the central panel.\nThe central panel polls each node's existing /panel/api/server/status\nendpoint over HTTP using the per-node ApiToken to populate the runtime\nstatus fields below.":
      'Node 表示已在中心面板注册的远程 3x-ui 兼容面板。中心面板使用每节点的 ApiToken，通过 HTTP 轮询节点现有的 /panel/api/server/status 接口，以填充以下运行状态字段。',
    "Guid is the remote panel's stable self-identifier (its panelGuid),\nlearned from each heartbeat. It is the globally stable node identity used\nto attribute online clients/inbounds to the physical node across a chain\nof nodes (#4983); panel-local autoincrement ids don't survive a hop.\nObserved-state only — never user-edited.":
      'Guid 是从每次心跳获取的远程面板稳定自标识符（panelGuid）。这是跨多级节点链路、将在线客户端和入站归属到物理节点的全局稳定身份（#4983）；面板本地自增 ID 不会跨节点保留。此字段仅反映观测状态，不由用户编辑。',
    'unix seconds, 0 = never': 'Unix 秒；0 表示从未发生。',
    'OnlineTotalCount also counts clients on inbounds this panel does not sync.':
      'OnlineTotalCount 还会统计本面板未同步的入站上的客户端。',
    "ParentGuid + Transitive are set only when a node is surfaced as part of a\nnode tree (#4983): direct nodes carry the master panel's own GUID, a\ntransitive sub-node carries its parent node's GUID. Transitive nodes are\nread-only projections (Id == 0, not persisted) — never edited or deployed.":
      '仅当节点作为节点树的一部分展示时才设置 ParentGuid 和 Transitive（#4983）：直接节点携带主面板自身 GUID，传递节点携带其父节点 GUID。传递节点是只读投影（Id == 0，不持久化），不会被编辑或部署。',
    'Heartbeat-updated fields. UpdatedAt advances on every probe even when\nthe row is otherwise unchanged so the UI\'s "last seen" tooltip is\ntruthful without us having to read LastHeartbeat separately.\nonline|offline|unknown':
      '由心跳更新的字段。每次探测都会更新 UpdatedAt，即使记录其他内容未变化也如此，因此 UI 的“最近上线”提示准确，无需单独读取 LastHeartbeat。状态值为 online、offline 或 unknown。',
    'Nil on legacy rows and responses: zero remains a valid measured value.':
      '旧版记录和响应中为 nil；0 仍是有效的测量值。',
    'XrayState and XrayError are captured from the remote node\'s /panel/api/server/status\nduring heartbeats. They let the central panel distinguish "panel API reachable"\n(status=online) from "Xray core itself has failed on the node" for monitoring.':
      'XrayState 和 XrayError 在心跳期间从远程节点的 /panel/api/server/status 获取，用于监控时区分“面板 API 可访问”（status=online）与“节点上的 Xray core 本身故障”。',
    'NodeMutationRequest is the node write/probe contract. ApiToken is accepted\nonly as input. On update, nil means keep the stored token; replacement and\nclearing are explicit and mutually exclusive.':
      'NodeMutationRequest 是节点写入/探测契约。ApiToken 仅作为输入接受。更新时 nil 表示保留已存令牌；替换和清除必须显式指定，且二者互斥。',
    'NodeOnlineObservation is for display only. It carries no live identities.':
      'NodeOnlineObservation 仅供显示，不包含实时身份信息。',
    'NodeTelemetry describes one host sample. Nil metrics were not measured.':
      'NodeTelemetry 描述一次主机采样；nil 指标表示未测量。',
    'NodeTrafficSnapshotV1 carries complete counters every tick; only unchanged structure is omitted.':
      'NodeTrafficSnapshotV1 每个周期都传递完整计数器；仅省略未变化的结构数据。',
    'NodeView is the browser/API read contract for nodes. Credentials are\nwrite-only: responses expose only whether a node has a token configured.':
      'NodeView 是浏览器/API 读取节点信息的契约。凭据仅可写入；响应只会说明节点是否已配置令牌。',
    'OutboundTraffics tracks traffic statistics for Xray outbound connections.':
      'OutboundTraffics 跟踪 Xray 出站连接的流量统计。',
    'PanelRestart describes the listener that took the restart call and the one that follows.':
      'PanelRestart 描述接收重启请求的监听器，以及重启后启用的监听器。',
    'PanelUpdateStatus reports the outcome of the most recently launched panel\nself-update. RunID lets the caller confirm this status belongs to the\nupdate it started rather than a stale result left over from an earlier\nrun; State is one of "pending", "success", or "failed". RunID is a decimal\nstring, not a JSON number: it\'s a formatted UnixNano timestamp, and\nJavaScript\'s number type can\'t represent that precisely (it exceeds\nNumber.MAX_SAFE_INTEGER), which would let two different runs round to the\nsame value on the wire and defeat the whole point of this field.':
      'PanelUpdateStatus 报告最近启动的面板自更新结果。调用方可通过 RunID 确认状态对应本次启动的更新，而非之前运行遗留的旧结果；State 为 "pending"、"success" 或 "failed"。RunID 使用十进制字符串而非 JSON 数字：它是格式化后的 UnixNano 时间戳，超出 JavaScript Number.MAX_SAFE_INTEGER，若使用数字会因精度不足使不同运行结果在传输时舍入为相同值。',
    "PeerActivity is one peer's live embedded-Device-reported state, the\ncounterpart of an Xray access-log entry: a tunnel logs no requests, only\nhandshakes and bytes.":
      'PeerActivity 表示嵌入式 Device 实时报告的单个 peer 状态，对应于 Xray 访问日志；隧道不会记录请求，只记录握手和字节数。',
    'Handshake is unix milliseconds, 0 when the peer has never connected.':
      'Handshake 为 Unix 毫秒时间戳；peer 从未连接时为 0。',
    'XrayState/XrayError are populated on successful probes even when the node\'s\nXray core is not healthy. The UI uses them for a distinct "panel ok, xray failed" indicator.':
      '即使节点的 Xray core 不健康，只要探测成功也会填充 XrayState/XrayError。UI 使用这些字段单独提示“面板正常，Xray 故障”。',
    "Readiness is the host's ability to run any kernel-mode inbound at all.":
      'Readiness 表示主机是否具备运行任意内核模式入站的条件。',
    'CertChainBytes is the sum of DER lengths of the presented peer chain.\nxray-core ML-DSA-65 REALITY needs >= 3500 bytes (constant lives in xray-core).':
      'CertChainBytes 是对端提供的证书链中各 DER 长度之和。xray-core 的 ML-DSA-65 REALITY 要求至少 3500 字节（常量定义于 xray-core）。',
    'CertChainValid ignores the name: a trusted chain presented for other names\nstill has serverNames the panel can offer instead of the failing SNI.':
      'CertChainValid 不考虑名称是否匹配：即使受信任证书链对应其他名称，仍可提供 serverNames 供面板替换失败的 SNI。',
    'PrivateTarget marks a target that resolves to a loopback/private/link-local\naddress: blocked before the probe unless the caller opted in, then flagged.':
      'PrivateTarget 标记解析为回环、私有或链路本地地址的目标：除非调用方明确允许，否则探测前会拦截；允许时仍会标记。',
    'RealityWatchEntry is what the admin sets per inbound: spare targets (host:port) in order\nof preference, and whether a dead target is replaced without asking.':
      'RealityWatchEntry 是管理员为每个入站设置的内容：按优先顺序排列的备用目标（host:port），以及是否自动替换不可用目标。',
    'RealityWatchEvent is one switch (To set) or a failed attempt to find a working spare.':
      'RealityWatchEvent 表示一次切换（设置 To）或一次寻找可用备用目标失败的尝试。',
    'ServerSettings is the "server" block of an AmneziaWG inbound\'s Settings\nJSON: the interface-level configuration shared by every client/peer. The\nlisten port is deliberately not duplicated here — it lives on the inbound\nrow itself (Inbound.Port), like every other protocol.':
      'ServerSettings 是 AmneziaWG 入站 Settings JSON 中的 "server" 块，包含所有客户端/peer 共用的接口级配置。监听端口不会在此重复定义，而是与其他协议一样存储于入站记录（Inbound.Port）中。',
    'ClientAllowedIPs is the export-only [Peer] AllowedIPs of client configs\n(#7072); blank keeps the full tunnel. Never touches server-side peers.':
      'ClientAllowedIPs 仅用于导出客户端配置中的 [Peer] AllowedIPs（#7072）；留空表示全隧道。不会影响服务器端 peer。',
    "ExternalInterface, IPv6Enabled, and IPv6ExternalInterface are live\nagain as of Phase 3.5 -- see the matching fields on Instance for what\nthey gate (internal/amneziawgnet's IPv6-address-alias mechanism).\nIPv6Subnet was never actually vestigial either: InstanceFromInbound\nalready consumes it (via serverAddressV6) to build the server's own\ntunnel address, same as always. Only RouteThroughXray, below, remains\ngenuinely vestigial as of the hard cutover to the embedded path\n(internal/amneziawgnet) -- read from existing stored settings for\nbackward compatibility, but not acted on by anything.":
      '从 Phase 3.5 起，ExternalInterface、IPv6Enabled 和 IPv6ExternalInterface 恢复生效；它们控制的功能见 Instance 对应字段（internal/amneziawgnet 的 IPv6 地址别名机制）。IPv6Subnet 一直也并非废弃字段：InstanceFromInbound 仍会通过 serverAddressV6 使用它构建服务器自身的隧道地址。只有下方 RouteThroughXray 在全面切换到嵌入式路径（internal/amneziawgnet）后确实已废弃；为保持向后兼容，仍读取已存设置，但不再执行任何操作。',
    'HeaderProtectionKey and ContentPaddingAddition are AmneziaWG 3.0\nfields, flat and top-level for the same tools/openapigen reason as\nthe block above; Obfuscation() below folds them back into\nObfuscation31\'s own identically named fields.\nHeaderProtectionKey is a base64 32-byte key; empty (the default)\ndisables AWG 3.0 header protection. A non-empty value requires\nevery one of S1-S4 above to be >= 12 -- ValidateObfuscation\nenforces this at save time, not just at IpcSet time.\nContentPaddingAddition is a "low-high" range or bare integer, the\nsame grammar and uint32 cap as H1-H4.':
      'HeaderProtectionKey 和 ContentPaddingAddition 是 AmneziaWG 3.0 字段。出于与上述配置块相同的 tools/openapigen 原因，它们以扁平顶层字段表示；下方 Obfuscation() 会将它们重新归入 Obfuscation31 中同名字段。HeaderProtectionKey 是 Base64 编码的 32 字节密钥；默认空值会禁用 AWG 3.0 头部保护。非空时，以上每个 S1–S4 都必须至少为 12；保存时由 ValidateObfuscation 校验，而不仅是在 IpcSet 时校验。ContentPaddingAddition 使用与 H1–H4 相同的 "low-high" 范围或整数语法及 uint32 上限。',
    "Obfuscation31's fields, repeated flat (not embedded) rather than\nnested under their own key: encoding/json would happily inline an\nembedded Obfuscation31 the same way, but the frontend's Go->Zod/TS\ngenerator (tools/openapigen) does not — it emits a genuinely nested\n`obfuscation31` object, which would silently diverge from the real\nwire JSON. See Obfuscation() below for the manager-facing conversion.":
      'Obfuscation31 的字段以扁平形式重复列出，而非嵌入或置于独立子对象中：encoding/json 可以内联嵌入的 Obfuscation31，但前端 Go→Zod/TS 生成器（tools/openapigen）不会这样处理，而会生成真正嵌套的 `obfuscation31` 对象，导致其与实际传输 JSON 不一致。管理器使用的转换方式见下方 Obfuscation()。',
    'KernelMode runs this inbound on the AmneziaWG kernel module (internal/amneziawgkern)\ninstead of the embedded amneziawg-go + gVisor stack.':
      'KernelMode 控制此入站是否使用 AmneziaWG 内核模块（internal/amneziawgkern），而不是嵌入式 amneziawg-go + gVisor 协议栈。',
    "PrimaryDNS/SecondaryDNS seed client configs' DNS line. Blank is\nmeaningful, so no omitempty: a dropped key resurrects frontend defaults.":
      'PrimaryDNS/SecondaryDNS 用于填充客户端配置中的 DNS 行。空值有明确含义，因此不使用 omitempty；省略字段会导致前端默认值重新生效。',
    "RandomTrailers/DisableCookies mirror Instance's identically named\nAmneziaWG 3.1 fields -- see that type's own doc comment for the real\nprotocol/interop details. Both real bool fields (not omitempty):\nbuildUAPIConfig always emits both lines explicitly so the\nreconfigure-in-place diff correctly notices a true->false edit, not\njust false->true.":
      'RandomTrailers/DisableCookies 对应 Instance 中同名的 AmneziaWG 3.1 字段；实际协议和互操作细节见该类型的说明。两者均为实际布尔字段，不使用 omitempty：buildUAPIConfig 始终显式输出这两行，使原地重配置差异能检测到 true→false，而不只是 false→true 的变化。',
    "RekeyAfterTime/RekeyTimeout/RejectAfterTime/KeepaliveTimeout/\nMaxHandshakeAttempts mirror Instance's identically named fields --\nsee that type's own doc comment for the grammar/width/real-default\ndetails. Flat and top-level for the same tools/openapigen reason as\nthe rest of this struct.":
      'RekeyAfterTime/RekeyTimeout/RejectAfterTime/KeepaliveTimeout/MaxHandshakeAttempts 对应 Instance 中同名字段；语法、位宽和实际默认值详见该类型的说明。出于与此结构体其他字段相同的 tools/openapigen 原因，这些字段以扁平顶层形式表示。',
    'Setting stores key-value configuration settings for the Huzf panel.':
      'Setting 存储 Huzf 面板的键值配置。',
    'Status represents comprehensive system and application status information.\nIt includes CPU, memory, disk, network statistics, and Xray process status.':
      'Status 表示完整的系统和应用状态信息，包括 CPU、内存、磁盘、网络统计及 Xray 进程状态。',
    "AmneziaWG gates the overview's AmneziaWG log view: Configured stays true\nwhile an inbound exists but its embedded interface isn't up yet, which\nis exactly when that view's event lines are worth reading.":
      'AmneziaWG 控制概览页的 AmneziaWG 日志视图：只要入站仍存在，即使其嵌入式接口尚未启动，Configured 仍为 true；此时查看事件日志尤其有用。',
    "SubBalancer is one extra JSON-subscription config document whose members are\nthe selected inbounds' proxy outbounds. SortOrder shares SubSortIndex semantics.":
      'SubBalancer 是额外的 JSON 订阅配置文档，其成员为所选入站的代理 outbound。SortOrder 与 SubSortIndex 语义相同。',
    'No gorm default:true — a bool default makes an explicit false at insert\ncollapse back to the column default (zero value is skipped).':
      '不设置 gorm default:true：布尔默认值会使插入时显式提供的 false 回退为列默认值（零值会被跳过）。',
    'inboundId -> leastLoad weight; absent entries mean 1.0. Only meaningful\nwith Strategy "leastLoad" — xray ignores costs on every other strategy.':
      'inboundId 到 leastLoad 权重的映射；未提供的条目按 1.0 处理。仅 Strategy 为 "leastLoad" 时有效；其他策略下 Xray 会忽略权重。',
    'SubBalancerProblem is one reason a balancer cannot emit what an operator expects.\nAdvisories never change the emitted config, and per-client losses are out of scope.':
      'SubBalancerProblem 表示负载均衡器无法按预期输出配置的一个原因。诊断提示不会改变输出配置，且不涉及逐客户端的配置损失。',
    'SubBalancerWithProblems embeds the row by value so it marshals flat; Problems is\nalways non-nil so the response shape is stable.':
      'SubBalancerWithProblems 按值嵌入记录，使其序列化为扁平结构；Problems 始终非 nil，以保持响应结构稳定。',
    "TgBotCapabilities is the browser-safe shape of the bot's own capabilities.":
      'TgBotCapabilities 是适用于浏览器的 bot 能力数据结构。',
    'GroupPrivacy off means the bot reads every group message; when it is on,\na bare /start in a group is invisible to the bot.':
      'GroupPrivacy 关闭时 bot 会读取群组中的所有消息；开启时，群组中单独发送的 /start 对 bot 不可见。',
    'Traffic represents network traffic statistics for Xray connections.\nIt tracks upload and download bytes for inbound or outbound traffic.':
      'Traffic 表示 Xray 连接的网络流量统计，跟踪入站或出站流量的上传和下载字节数。',
    'User represents a user account in the Huzf panel.': 'User 表示 Huzf 面板中的用户账户。',
    "WireguardDevice is an additional peer sharing its client's quota and lifecycle.\nThe original client credentials remain the primary device for compatibility.":
      'WireguardDevice 是附加 peer，与客户端共用配额和生命周期。为保持兼容，原客户端凭据仍作为主设备。',
    'Successful response': '请求成功。',
    'Error response': '请求失败。',
    'No authenticated panel session cookie.': '未提供已认证的面板会话 Cookie。',
    'Current panel (basePath aware)': '当前面板（自动适配基础路径）。',
    'Scoped API token from Settings → Security → API Token. Send as `Authorization: Bearer <token>`.':
      '在“设置 → 安全 → API 令牌”创建的限定范围 API 令牌。通过 `Authorization: Bearer <token>` 请求头发送。',
    'Session cookie set by POST /login. Browser-only.':
      '由 POST /login 设置的会话 Cookie；仅供浏览器会话使用。',
    'Shape is selected by type; see x-websocket-events on GET /ws.':
      '负载结构由 type 字段决定；参见 GET /ws 的 x-websocket-events。',
    'Server emission time in Unix milliseconds.': '服务器发送消息的时间，使用 Unix 毫秒时间戳。',
    'Present for native TUIC samples and for clients served by managed nodes; omitted Xray samples default to xray.':
      '原生 TUIC 采样及由受管节点提供服务的客户端会带此字段；省略时表示 Xray 采样，默认值为 xray。',
    'Sampling interval used to calculate client speed, in milliseconds.':
      '用于计算客户端速度的采样间隔（毫秒）。',
    'Empty lists mean no active tags, absent GUIDs mean no usable report, and null denotes legacy nodes without per-inbound activity. The reserved NUL tag (U+0000) marks a partial report. Unlisted inbounds stay unknown.':
      '空列表表示没有活动 tag；缺少 GUID 表示没有可用报告；null 表示旧版节点不提供按入站统计的活动数据。保留的 NUL tag（U+0000）表示部分报告；未列出的入站状态仍为未知。',
    'Client email must not be exactly `.` or `..`. Existing reserved-name clients can be read, renamed to a valid name, or deleted using the query-parameter /get, /update and /del aliases. Fields the server fills in when they are omitted — a valid value sent by the caller is never overwritten. Re-adding an email that already exists, with its stored `subId`, reuses the stored `id`, `password`, `auth` and `secret` instead of minting new ones, so the identity stays in sync across its inbounds.\n\n- **VLESS / VMess** — `id`, a fresh UUID\n- **Trojan** — `password`\n- **Shadowsocks** — `password`. On a `2022-blake3-*` inbound a supplied password that does not base64-decode to the key length of the cipher (16 or 32 bytes) is replaced by a generated key and the call still succeeds, so read the client back if you did not let the server pick. Legacy ciphers keep any non-empty password\n- **Hysteria** — `auth`\n- **mtproto** — `secret`, a FakeTLS secret derived from the fronting domain of the inbound, or from `www.cloudflare.com` when it has none\n- **WireGuard** — `privateKey` and `publicKey` when both are blank, or `publicKey` alone when only a `privateKey` was sent, plus `allowedIPs`: one free `/32` taken from the /24 the existing peers of that inbound already sit in, or from `10.0.0.0/24` when it has none\n\nAccepted on the same body but never generated: `preSharedKey` and `keepAlive` (WireGuard), `adTag` (mtproto).\n\nWireGuard is the only one of these that can fail. Allocation widens the search to the containing /16 before giving up with `inbound <id>: wireguard: no free address available in <scope>`, and an `allowedIPs` supplied by the caller is validated instead of allocated: `inbound <id>: wireguard: allowedIPs entry <entry> overlaps <address> used by another client` when its range overlaps an address or prefix a different client of that same inbound holds, or `... used by a client on <inbound>` when the holder sits on another WireGuard or AmneziaWG inbound. Ranges are compared, not strings, so `10.0.0.9/24` collides with `10.0.0.5/32`; a `/0` entry collides with every address of its family another client holds, and only a `0.0.0.0/0` or `::/0` default route that is already stored (legacy peers) keeps nobody out. Allocation likewise skips every address inside a prefix another client holds. The same validation runs on POST /panel/api/clients/{email}/attach, where a client that already carries an address brings it along.\n\nAn `inboundIds` entry that names no existing inbound rejects the whole call before anything is written. Past that, the inbounds are applied concurrently and independently: one that fails no longer stops the others, so a `success:false` response can still have created the client on the rest. Every error names the inbound it came from (`inbound 7: <message>`), and several failures are reported together, one per line. `limitHwid` is applied only when every inbound succeeded, so re-run the call after fixing the failure.\n\nFor node-backed inbounds, `obj.nodeResults` reports each affected node. `applied` means the direct peer acknowledged the change with no reported downstream work, `pending` means a locally saved change still needs reconciliation, and `failed` means a local inbound write failed. For several inbounds on one node, the least complete result is reported. `obj.nodePending` is true when any local change still needs reconciliation. The outer `success` continues to report local save success. `obj` is null when no node result is available.':
      '客户端邮箱不能恰好为 `.` 或 `..`。已存在的保留名称客户端可通过 /get、/update 和 /del 的查询参数别名读取、重命名为有效名称或删除。省略字段时服务器会自动补齐，但不会覆盖调用方提供的有效值。若重新添加已存在的邮箱并提供其已存储的 `subId`，则复用原有 `id`、`password`、`auth` 和 `secret`，确保各入站中的客户端身份一致。\n\n- **VLESS / VMess**：`id`（新生成的 UUID）\n- **Trojan**：`password`\n- **Shadowsocks**：`password`。对于 `2022-blake3-*` 入站，如果提供的密码无法 Base64 解码为该 cipher 所需长度（16 或 32 字节），服务器会替换为生成的密钥，但请求仍会成功；若未让服务器生成密钥，请读取客户端记录以获取实际值。旧版 cipher 会保留任意非空密码。\n- **Hysteria**：`auth`\n- **mtproto**：`secret`（根据入站前置域名生成的 FakeTLS secret；未设置时使用 `www.cloudflare.com`）\n- **WireGuard**：`privateKey` 和 `publicKey` 均为空时生成两者；仅提供 `privateKey` 时生成 `publicKey`。同时分配空闲的 `allowedIPs` `/32`，优先从该入站现有 peer 所在的 /24 网段分配；没有现有 peer 时使用 `10.0.0.0/24`。\n\n请求体还接受但不会自动生成：WireGuard 的 `preSharedKey`、`keepAlive`，以及 mtproto 的 `adTag`。\n\n这些协议中只有 WireGuard 可能失败。分配地址时会将搜索范围扩大到所属 /16，耗尽后返回 `inbound <id>: wireguard: no free address available in <scope>`。调用方提供的 `allowedIPs` 会经过验证而非重新分配：若范围与同一入站其他客户端持有的地址或前缀重叠，会报告冲突；若地址由其他 WireGuard 或 AmneziaWG 入站的客户端持有，错误会指出对应入站。比较基于网段而不是字符串，例如 `10.0.0.9/24` 与 `10.0.0.5/32` 冲突。`/0` 会与同地址族的所有其他客户端地址冲突；只有存储中已有 `0.0.0.0/0` 或 `::/0` 默认路由（旧版 peer）时，该路由才不会阻止任何人。分配时同样会跳过其他客户端前缀内的地址。POST /panel/api/clients/{email}/attach 也执行相同验证，客户端已有地址会随之带入。\n\n若 `inboundIds` 中有不存在的入站，请求会在写入前整体拒绝。之后，各入站会并发且独立处理：一个失败不会阻止其他入站，因此 `success:false` 时客户端仍可能已在其他入站创建。每条错误都会注明来源入站（`inbound 7: <message>`），多项错误逐行返回。只有所有入站成功时才会应用 `limitHwid`；修复失败后请重新调用。\n\n对于节点托管的入站，`obj.nodeResults` 会返回各受影响节点的结果：`applied` 表示直接节点已确认且没有后续待处理工作；`pending` 表示本地已保存变更，但仍需协调；`failed` 表示本地入站写入失败。同一节点上有多个入站时，返回最未完成的结果。任一变更仍待协调时 `obj.nodePending` 为 true。外层 `success` 仍表示本地保存是否成功；没有节点结果时 `obj` 为 null。',
    'Switching Protocols. WebSocket messages use WebSocketEnvelope.':
      '协议切换成功。WebSocket 消息使用 WebSocketEnvelope 格式。',
    'Optional display label.': '可选的显示名称。',
    'Subscription URL (required). Must be a public http(s) address; private/internal targets are blocked unless allowPrivate is true.':
      '订阅 URL（必填）。必须是公共 http(s) 地址；除非 allowPrivate 为 true，否则会阻止私有或内部目标。',
    'Prefix for generated outbound tags. Defaults to the lowest free "sub<N>-" prefix.':
      '生成的 outbound tag 前缀。默认使用最小的可用 "sub<N>-" 前缀。',
    'Custom User-Agent sent when fetching this subscription. Defaults to "3x-ui-outbound-sub/1.0".':
      '获取此订阅时发送的自定义 User-Agent。默认值为 "3x-ui-outbound-sub/1.0"。',
    'Seconds between auto-refreshes. Default 600.': '自动刷新的间隔秒数，默认 600。',
    'Whether the subscription is active. Default true.': '是否启用订阅，默认 true。',
    'Allow the URL to point at a private/internal/loopback address. Default false.':
      '允许 URL 指向私有、内部或回环地址，默认 false。',
    "Skip TLS certificate verification when fetching the subscription's URL. Default false.":
      '获取订阅 URL 时跳过 TLS 证书验证，默认 false。',
    "Place this subscription's outbounds before the manual template outbounds. Default false.":
      '将此订阅的 outbound 放在手动模板 outbound 之前，默认 false。',
    'Display label, used as the config remarks (required).': '显示名称，用作配置备注（必填）。',
    'Balancer strategy: "leastLoad", "leastPing", "roundRobin" or "random". Default "random".':
      '负载均衡策略："leastLoad"、"leastPing"、"roundRobin" 或 "random"。默认 "random"。',
    'Repeated form keys selecting the member inbounds (required, at least one).':
      '通过重复的表单键选择成员入站（必填，至少一个）。',
    'leastLoad only: JSON object mapping inbound id to a static weight > 0, e.g. {"3":0.2}. Lower weight = picked more often; absent ids weigh 1. Rejected for other strategies; entries for unselected inbounds are dropped.':
      '仅适用于 leastLoad：JSON 对象将入站 ID 映射到大于 0 的静态权重，例如 {"3":0.2}。权重越低越常被选中；未指定的 ID 权重为 1。其他策略不接受此参数，未选入站的条目会被丢弃。',
    '1-based position in the subscription list. Default 1.': '订阅列表中的 1 起始位置，默认 1。',
    'Whether the balancer is emitted. Default true on create; unchanged when omitted on update.':
      '是否输出此负载均衡器。创建时默认 true；更新时省略则保持不变。',
    'Panel admin username.': '面板管理员用户名。',
    'Panel admin password.': '面板管理员密码。',
    'OTP code when 2FA is enabled. Omit otherwise.': '启用双因素认证时提供 OTP 验证码；否则省略。',
    'Opaque revision of the last validated complete catalog. Omit when no catalog is cached.':
      '最近一次验证的完整目录的不透明 revision；没有缓存目录时省略。',
    'Inbound ID.': '入站 ID。',
    'Inbound ID on the receiver.': '接收端上的入站 ID。',
    'Required on a master push.': '主面板推送时必填。',
    'Expected receiver inbound tag.': '预期的接收端入站 tag。',
    'Desired remark. Omit or pass an empty string to clear it.':
      '要设置的备注；省略或传入空字符串可清除备注。',
    'Pending client emails on this receiver. Send one to 64 repeated form values.':
      '接收端上待处理的客户端邮箱；使用重复表单值提交 1 至 64 个邮箱。',
    'JSON-encoded inbound payload.': '以 JSON 编码的入站数据。',
    'Stable GUID of the pushing master panel.': '推送方主面板的稳定 GUID。',
    'Client traffic rows; only email/up/down are read.':
      '客户端流量记录；仅读取 email、up 和 down。',
    'Master inbound ID.': '主入站 ID。',
    'Bucket size in seconds. Allowed: 2, 5, 30, 60, 180, 360, 720, 1440, 2880, 10080.':
      '时间桶大小（秒）。允许值：2、5、30、60、180、360、720、1440、2880、10080。',
    'cpu | mem | swap | netUp | netDown | pktUp | pktDown | diskRead | diskWrite | diskUsage | tcpCount | udpCount | online | load1 | load5 | load15.':
      '指标：cpu、mem、swap、netUp、netDown、pktUp、pktDown、diskRead、diskWrite、diskUsage、tcpCount、udpCount、online、load1、load5、load15。',
    'xrAlloc | xrSys | xrHeapObjects | xrNumGC | xrPauseNs.':
      'Xray 指标：xrAlloc、xrSys、xrHeapObjects、xrNumGC、xrPauseNs。',
    'Outbound tag from the observatory config.': '来自 observatory 配置的 outbound tag。',
    'Use nodes to check managed nodes, or versions to list recent stable release tags instead of host status.':
      '传入 nodes 检查受管节点；传入 versions 返回近期稳定版本标签列表，而非本机状态。',
    'Stable version for this run only (e.g. v2.0.0). Do not combine with dev. Docker requires a compatible host updater and uses the numeric image tag.':
      '仅本次使用的稳定版本（如 v2.0.0），不可与 dev 同传。Docker 需更新宿主机更新器，使用不带 v 的镜像标签。',
    'Xray tag (e.g. v25.10.31) or "latest".': 'Xray tag（例如 v25.10.31）或 "latest"。',
    "Override this run's channel. Docker rejects dev=true. Omit to use the default channel.":
      '覆盖本次更新通道。Docker 不支持 dev=true；省略则使用默认通道。',
    'true = dev channel, false = stable.': 'true 表示 dev 通道，false 表示 stable 通道。',
    'Filename of the data file to refresh.': '要刷新的数据文件名。',
    'Number of trailing log lines.': '要返回的末尾日志行数。',
    'Minimum log level filter.': '最低日志级别筛选条件。',
    'Read system logs instead of the panel log.': '读取系统日志而不是面板日志。',
    'Keyword filter — only lines containing this string.': '关键字筛选；仅返回包含此字符串的行。',
    '"true" to include direct (freedom) traffic lines.':
      '设为 "true" 可包含直连（freedom）流量日志。',
    '"true" to include blocked (blackhole) traffic lines.':
      '设为 "true" 可包含拦截（blackhole）流量日志。',
    '"true" to include proxy traffic lines.': '设为 "true" 可包含代理流量日志。',
    'Maximum peer rows and event lines to return.': '返回的 peer 记录和事件日志行数上限。',
    'Keyword filter — only rows/lines containing this string.':
      '关键字筛选；仅返回包含此字符串的记录或日志行。',
    'Database backup or migration file to upload.': '要上传的数据库备份或迁移文件。',
    "Keep this machine's addresses, certificates, node identity, and network traffic interface selection. Default true.":
      '保留此主机的地址、证书、节点身份和网络流量接口选择。默认 true。',
    'Server Name Indication to generate the ECH config for.':
      '用于生成 ECH 配置的 Server Name Indication。',
    'Path to a certificate file on the server. Takes precedence over certContent.':
      '服务器上的证书文件路径；优先于 certContent。',
    'Inline PEM (or DER) certificate content, used when certFile is empty.':
      '内联 PEM（或 DER）证书内容；certFile 为空时使用。',
    'Remote server as domain or domain:port (default port 443), e.g. cloudflare-dns.com.':
      '远程服务器域名或 domain:port（默认端口 443），例如 cloudflare-dns.com。',
    'Ping a private/internal/loopback server (LAN, Docker service name). Default false (SSRF guard blocks it and the error response sets obj.privateTarget=true).':
      '允许 ping 私有、内部或回环服务器（局域网地址、Docker 服务名）。默认 false；SSRF 防护会拦截请求，并在错误响应中设置 obj.privateTarget=true。',
    'Candidate target as host or host:port (default port 443), e.g. www.cloudflare.com:443.':
      '候选目标，格式为主机名或 host:port（默认端口 443），例如 www.cloudflare.com:443。',
    'SNI the handshake sends and the certificate is verified against (the inbound serverNames). Defaults to the target host, which a fronting proxy answers with its default certificate.':
      'TLS 握手发送并用于验证证书的 SNI（对应入站 serverNames）。默认使用目标主机名；此时前置代理会返回其默认证书。',
    'PROXY protocol version the target expects (matches the inbound xver). 0 = none.':
      '目标所需的 PROXY protocol 版本（与入站 xver 对应）；0 表示不使用。',
    'Probe a private/internal/loopback target (LAN, Docker service name). Default false (SSRF guard blocks it and the response sets privateTarget=true).':
      '允许探测私有、内部或回环目标（局域网地址、Docker 服务名）。默认 false；SSRF 防护会拦截请求，并设置 privateTarget=true。',
    'Optional comma-separated tokens: domain[:port], IP[:port], or CIDR (e.g. 104.16.0.0/24). When omitted, the realityScanCandidates setting is probed (the built-in seed list if that setting is empty).':
      '可选的逗号分隔目标：domain[:port]、IP[:port] 或 CIDR（例如 104.16.0.0/24）。省略时探测 realityScanCandidates 设置；该设置为空时使用内置候选列表。',
    'Restrict candidates to clients on this inbound.': '仅选择此入站上的客户端。',
    'Comma-separated target IDs. Required for freeze and if no source ID is specified.':
      '逗号分隔的目标 ID。freeze 时必填；未指定源 ID 时也必填。',
    '1-indexed page, defaults to 1.': '页码从 1 开始，默认 1。',
    'Match email and either comment (with a source) or group.':
      '匹配 email，以及 comment（指定来源时）或 group。',
    'Filter by exact group when there is no source.': '未指定来源时按完全匹配的分组筛选。',
    'Freeze the eligible IDs matching search and group, independently of page.':
      '冻结符合搜索和分组条件的所有 ID，不受当前页码影响。',
    'Search a frozen selection was taken under; rows outside it report inScope false.':
      '冻结选择时使用的搜索条件；范围外记录的 inScope 为 false。',
    'Group a frozen selection was taken under; rows outside it report inScope false.':
      '冻结选择时使用的分组条件；范围外记录的 inScope 为 false。',
    'Optional case-insensitive substring. Percent and underscore are literal.':
      '可选的不区分大小写子字符串。百分号和下划线按字面匹配。',
    '1-indexed page number. Defaults to 1.': '页码从 1 开始，默认 1。',
    'Rows per page. Defaults to 25, capped at 200.': '每页行数，默认 25，最多 200。',
    'Case-insensitive substring match on email, subId, comment, UUID, password, auth or Telegram ID.':
      '在 email、subId、comment、UUID、password、auth 或 Telegram ID 中进行不区分大小写的子字符串匹配。',
    'CSV status buckets: online, active, deactive, depleted or expiring. Values are ORed.':
      'CSV 状态类别：online、active、deactive、depleted 或 expiring；多个值按 OR 匹配。',
    'CSV inbound protocols: vmess, vless, trojan, shadowsocks, wireguard, hysteria, http, mixed, tunnel, tun, mtproto or amneziawg. Values are ORed.':
      'CSV 入站协议：vmess、vless、trojan、shadowsocks、wireguard、hysteria、http、mixed、tunnel、tun、mtproto 或 amneziawg；多个值按 OR 匹配。',
    'CSV positive inbound IDs. Values are ORed; invalid or non-positive IDs are ignored.':
      'CSV 正数入站 ID；多个值按 OR 匹配，无效或非正数 ID 将被忽略。',
    'Sort key. An omitted or unknown value falls back to client ID ascending.':
      '排序键；省略或指定未知值时，按客户端 ID 升序排列。',
    'Sort direction. Only descend selects descending order; otherwise ascending.':
      '排序方向；仅 descend 表示降序，其他值均为升序。',
    'Inclusive minimum expiry time in Unix milliseconds. Zero or negative means unset.':
      '到期时间的包含式下限（Unix 毫秒）；零或负数表示不设置。',
    'Inclusive maximum expiry time in Unix milliseconds. Zero or negative means unbounded.':
      '到期时间的包含式上限（Unix 毫秒）；零或负数表示不设上限。',
    'Inclusive minimum combined upload and download usage in bytes. Zero means unset.':
      '上传与下载总用量的包含式下限（字节）；零表示不设置。',
    'Inclusive maximum combined upload and download usage in bytes. Zero means unbounded.':
      '上传与下载总用量的包含式上限（字节）；零表示不设上限。',
    'on selects clients with an interval or calendar-day reset; off selects clients without either.':
      'on 选择启用了间隔或日历日期重置的客户端；off 选择两者均未启用的客户端。',
    'yes selects clients with a non-zero Telegram ID; no selects clients without one.':
      'yes 选择 Telegram ID 非零的客户端；no 选择未设置 Telegram ID 的客户端。',
    'yes selects clients with a non-blank comment; no selects clients without one.':
      'yes 选择 comment 非空白的客户端；no 选择未设置 comment 的客户端。',
    'CSV group names, matched case-insensitively after trimming. Values are ORed.':
      'CSV 分组名称；去除首尾空白后不区分大小写匹配，多个值按 OR 匹配。',
    'Client email (unique identifier).': '客户端邮箱（唯一标识符）。',
    'Exact subscription ID (URL-encoded).': '精确的订阅 ID（需进行 URL 编码）。',
    'Telegram user ID (numeric).': 'Telegram 用户 ID（数字）。',
    'Client fields: email, subId, id (uuid), password, auth, flow, totalGB, expiryTime, limitIp, limitHwid, tgId (numeric Telegram user ID, 0 = none), comment, enable. Protocol-specific: secret and adTag (mtproto), privateKey, publicKey, preSharedKey, allowedIPs and keepAlive (WireGuard).':
      '客户端字段：email、subId、id（uuid）、password、auth、flow、totalGB、expiryTime、limitIp、limitHwid、tgId（数字 Telegram 用户 ID，0 表示无）、comment、enable。协议专属字段：secret 和 adTag（mtproto），privateKey、publicKey、preSharedKey、allowedIPs 和 keepAlive（WireGuard）。',
    'Inbound IDs to attach the client to. At least one required.':
      '要关联客户端的入站 ID，至少提供一个。',
    'Current cutoff in Unix milliseconds; 0 unlimited, negative first-use duration.':
      '当前截止时间（Unix 毫秒）；0 表示无限，负数表示首次使用后开始计时。',
    'Fixed interval in days; 0 disabled.': '固定间隔天数；0 表示禁用。',
    'Monthly calendar day 1-31; 0 disabled.': '每月日历日 1–31；0 表示禁用。',
    'Weekly calendar day 1-7 (Monday-Sunday); 0 disabled.':
      '每周日历日 1–7（星期一至星期日）；0 表示禁用。',
    'Maximum renewals; 0 unlimited.': '最多续期次数；0 表示不限制。',
    'Renewals already consumed; defaults to 0.': '已使用的续期次数，默认 0。',
    'Current client email (unique identifier).': '当前客户端邮箱（唯一标识符）。',
    'Internal node sync. Pass 1 to request runtime convergence status.':
      '内部节点同步参数；传入 1 以请求运行时收敛状态。',
    'Pass 1 to retain the xray_client_traffic row after deletion.':
      '传入 1 可在删除后保留 xray_client_traffic 记录。',
    'Client email.': '客户端邮箱。',
    'Expected client identity digest.': '预期的客户端身份摘要。',
    'The previously bound node record ID.': '先前绑定的节点记录 ID。',
    'Inbound IDs to attach.': '要关联的入站 ID。',
    'Inbound IDs to detach.': '要解除关联的入站 ID。',
    'Client email (unique across the panel).': '客户端邮箱（在整个面板内唯一）。',
    "Subscription ID, taken from the client's subId field.": '订阅 ID，取自客户端的 subId 字段。',
    'Stable client record ID.': '稳定的客户端记录 ID。',
    'Node ID.': '节点 ID。',
    'cpu | mem.': 'cpu 或 mem。',
    'Host Group ID.': '主机组 ID。',
    'Comma-separated tool groups to expose: inbounds, clients, server, panel. Omit for all. call_api and get_openapi_spec are always included.':
      '以逗号分隔要开放的工具组：inbounds、clients、server、panel。省略表示全部开放。始终包含 call_api 和 get_openapi_spec。',
    'Current admin username.': '当前管理员用户名。',
    'Current admin password.': '当前管理员密码。',
    'Desired new username.': '要设置的新用户名。',
    'Desired new password.': '要设置的新密码。',
    'Human-readable label, e.g. "central-panel-a".': '便于识别的名称，例如 "central-panel-a"。',
    'admin (default), monitor, node-sync, or node-admin. node-admin inherits node-sync and may also start a panel update.':
      'admin（默认）、monitor、node-sync 或 node-admin。node-admin 包含 node-sync 权限，并可启动面板更新。',
    'Future Unix milliseconds, or 0 for no expiry.': '未来的 Unix 毫秒时间戳；0 表示永不过期。',
    'Token row ID.': '令牌记录 ID。',
    'Stored scope expected by the operator.': '操作者预期的已存储 scope。',
    'New enabled state.': '新的启用状态。',
    'Full Xray JSON config template.': '完整的 Xray JSON 配置模板。',
    'URL used for outbound reachability tests. Defaults to https://www.google.com/generate_204.':
      '用于测试 outbound 连通性的 URL。默认值为 https://www.google.com/generate_204。',
    'Required when action=reg.': 'action=reg 时必填。',
    'Required when action=license.': 'action=license 时必填。',
    'Non-negative hours between automatic rotations. Required when action=interval; 0 disables rotation.':
      '自动轮换间隔小时数，必须为非负数。action=interval 时必填；0 表示禁用轮换。',
    'Required when action=servers.': 'action=servers 时必填。',
    'Required when action=setKey.': 'action=setKey 时必填。',
    'Required when action=addKey.': 'action=addKey 时必填。',
    'Outbound tag to reset (e.g. "proxy", "direct").':
      '要重置的 outbound tag（例如 "proxy"、"direct"）。',
    'JSON-encoded single outbound to test (required).': '要测试的单个 outbound JSON（必填）。',
    'JSON array of all outbounds — used to resolve dialerProxy chains.':
      '所有 outbound 的 JSON 数组，用于解析 dialerProxy 链。',
    'JSON array of outbound configs to test (required).':
      '要测试的 outbound 配置 JSON 数组（必填）。',
    'Comma-separated balancer tags to query (e.g. "b1,b2").':
      '要查询的负载均衡器 tag，使用逗号分隔（例如 "b1,b2"）。',
    'Balancer tag (required).': '负载均衡器 tag（必填）。',
    'Target domain. Either domain or ip is required.': '目标域名；domain 和 ip 必须至少提供一个。',
    'Target IP. Either domain or ip is required.': '目标 IP；domain 和 ip 必须至少提供一个。',
    'Target port (optional).': '目标端口（可选）。',
    'Simulate arrival on this inbound (optional).': '模拟连接到达此入站（可选）。',
    'Sniffed protocol such as http, tls, bittorrent (optional).':
      '嗅探到的协议，例如 http、tls、bittorrent（可选）。',
    'User attribution for user-based rules (optional).': '用于用户规则的用户标识（可选）。',
    'Database file name inside the asset folder, e.g. geosite.dat (required).':
      '资源目录中的数据库文件名，例如 geosite.dat（必填）。',
    'Case-insensitive substring filter on the category code.':
      '按类别代码进行不区分大小写的子字符串筛选。',
    'Rows to skip. Defaults to 0.': '跳过的行数，默认 0。',
    'Rows to return, capped at 500. Omit it to return every category — the index is small and the panel filters it client-side.':
      '返回行数，最多 500。省略时返回所有类别；索引较小，由面板在客户端筛选。',
    'Database file name inside the asset folder (required).': '资源目录中的数据库文件名（必填）。',
    'Category code, case-insensitive, e.g. google (required).':
      '类别代码，不区分大小写，例如 google（必填）。',
    'Case-insensitive substring filter on the rule value.':
      '按规则值进行不区分大小写的子字符串筛选。',
    'Rows to return, capped at 500. Defaults to the cap.': '返回行数，最多 500；默认返回上限数量。',
    'Comma-separated routing tokens, e.g. "geosite:google,geosite:blabla". Max 500 per request.':
      '逗号分隔的路由 token，例如 "geosite:google,geosite:blabla"；每次请求最多 500 个。',
    'Subscription id.': '订阅 ID。',
    '"up" to raise priority, anything else to lower it.':
      '传入 "up" 提高优先级，其他值降低优先级。',
    'Subscription URL to preview (required).': '要预览的订阅 URL（必填）。',
    'Custom User-Agent sent while fetching the preview.': '获取预览时发送的自定义 User-Agent。',
    'Allow a private/internal/loopback URL. Default false.':
      '允许使用私有、内部或回环 URL，默认 false。',
    'Skip TLS certificate verification. Default false.': '跳过 TLS 证书验证，默认 false。',
    'Balancer id.': '负载均衡器 ID。',
    'Traffic and expiry: <code>upload=N; download=N; total=N; expire=TS</code>':
      '流量和到期信息：<code>upload=N; download=N; total=N; expire=TS</code>',
    'Base64-encoded subscription display name': 'Base64 编码的订阅显示名称。',
    'Link to the subscription info page': '订阅信息页链接。',
    'Support contact URL configured in settings': '在设置中配置的支持联系 URL。',
    'Suggested polling interval in minutes (e.g. <code>10</code>)':
      '建议的轮询间隔（分钟），例如 <code>10</code>。',
    'Base64-encoded announcement string': 'Base64 编码的公告字符串。',
    '<code>true</code> or <code>false</code> — whether routing rules are included':
      '<code>true</code> 或 <code>false</code>，表示是否包含路由规则。',
    'Global routing rules for client apps that support them (e.g. Happ)':
      '适用于支持该功能的客户端应用（例如 Happ）的全局路由规则。',
    'Client subscription ID.': '客户端订阅 ID。',
    'Set to "info" to get the subscription status view-model as JSON instead of the links.':
      '设为 "info" 时，以 JSON 返回订阅状态视图模型，而不是链接。',
    'Subscription is available. Headers match GET; no response body.':
      '订阅可用。响应头与 GET 相同；无响应正文。',
    'No enabled client matches the subscription ID.': '没有启用的客户端与此订阅 ID 匹配。',
    'Subscription generation failed.': '生成订阅失败。',
    'No enabled client matches the subscription ID. Empty body.':
      '没有启用的客户端与此订阅 ID 匹配。响应正文为空。',
    'Database lookup failed. Empty body.': '数据库查询失败。响应正文为空。',
    'Two authentication modes are supported. UI sessions use a cookie set by the login endpoint. Programmatic clients (bots, scripts, remote panels) authenticate with a Bearer token taken from Settings → Security → API Token. Both work for every endpoint under /panel/api/*.':
      '支持两种认证方式：界面会话使用登录接口设置的 Cookie；程序化客户端（机器人、脚本、远程面板）使用“设置 → 安全 → API 令牌”中的 Bearer 令牌。两种方式均适用于 /panel/api/* 下的所有端点。',
    'Manage inbound configurations and their clients. All endpoints live under /panel/api/inbounds and require a logged-in session or Bearer token. Link-generating endpoints honour forwarded headers only when the request comes from a configured trusted proxy.':
      '管理入站配置及其客户端。所有端点位于 /panel/api/inbounds 下，需要已登录会话或 Bearer 令牌。仅当请求来自已配置的受信代理时，生成链接的端点才会信任转发请求头。',
    'Available to panel sessions, admin, node-admin, and node-sync tokens. The catalog queries only metadata columns. An empty catalog is returned as an empty array.':
      '面板会话、admin、node-admin 和 node-sync 令牌均可使用。目录仅查询元数据列；无内容时返回空数组。',
    'Uses the authenticated panel user’s inbound. WireGuard reads the current clients array or the legacy peers array. AmneziaWG reads clients. Peer pages preserve stored order and return the total peer count and absolute offset.':
      '使用已认证面板用户的入站。WireGuard 读取当前 clients 数组或旧版 peers 数组，AmneziaWG 读取 clients。Peer 分页保持存储顺序，并返回 peer 总数和绝对偏移量。',
    'Returns newline-delimited InboundInfoPage objects from one stored snapshot. Each contains at most 50 peers. Export consumers must check offsets and the total before publishing a completed download.':
      '从同一存储快照以换行分隔形式返回 InboundInfoPage 对象，每页最多包含 50 个 peer。导出方发布完整下载前必须检查偏移量和总数。',
    'Ordered peer pages from one inbound snapshot.': '来自同一入站快照的有序 peer 分页。',
    'Invalid inbound or no tunnel peers available for export.': '入站无效或没有可导出的隧道 peer。',
    'Internal master-to-node operation. The receiver checks the expected tag, local ownership and stored client memberships before saving the remark. An ambiguous scope or matching pending client returns HTTP 200 with success:false and obj.deleteFenceBlocked:true. The operation leaves client attachments and the running core intact.':
      '内部主面板到节点的操作。接收端保存备注前会检查预期 tag、本地所有权和已存客户端关联。若范围不明确或存在匹配的待处理客户端，则返回 HTTP 200、success:false 和 obj.deleteFenceBlocked:true。此操作不会更改客户端关联或运行中的 core。',
    'Array of {childId, name, alpn, path, dest, xver, sortOrder} entries. Leave dest empty to auto-resolve from the child inbound\'s listen+port; set it (e.g. "8443", "127.0.0.1:8443", "/dev/shm/x.sock") to override.':
      '由 {childId, name, alpn, path, dest, xver, sortOrder} 条目组成的数组。dest 留空时根据子入站的 listen+port 自动解析；也可显式设置，例如 "8443"、"127.0.0.1:8443" 或 "/dev/shm/x.sock"。',
    'System status, log retrieval, certificate generators, Xray binary management, and backup/restore. All under /panel/api/server.':
      '系统状态、日志读取、证书生成、Xray 二进制管理以及备份和恢复。端点均位于 /panel/api/server 下。',
    'Manage clients as first-class entities that can be attached to one or more inbounds. A single client row drives the settings.clients entry in every inbound it belongs to. Endpoints live under /panel/api/clients.':
      '将客户端作为独立实体管理，并可关联到一个或多个入站。单个客户端记录会驱动其所属每个入站的 settings.clients 项。端点位于 /panel/api/clients 下。',
    'Query-parameter alias for the path endpoint. Use email=. or email=.. to manage legacy reserved names without URL dot-segment normalization.':
      '路径接口的查询参数别名。使用 email=. 或 email=.. 可管理旧版保留名称，避免 URL 点段规范化。',
    'Internal node push. Resolve the record ID for the expected client identity.':
      '内部节点推送操作：解析预期客户端身份对应的记录 ID。',
    'Matches the exact subscription ID and orders results by client ID. Returns an array of the same payloads as GET /clients/get/:email, since multiple clients can share a subscription ID. Includes disabled, expired and unattached clients. An unknown ID returns HTTP 200 with success:false, obj:null and a record-not-found message, matching the email lookup. Requires an admin token or a panel login session.':
      '精确匹配订阅 ID，并按客户端 ID 排序。由于多个客户端可能共用订阅 ID，结果为数组，元素结构与 GET /clients/get/:email 相同。结果包含已禁用、已过期及未关联的客户端。未知 ID 与邮箱查询类似，返回 HTTP 200、success:false、obj:null 及记录未找到消息。需要 admin 令牌或面板登录会话。',
    'Client email must not be exactly `.` or `..`. Existing reserved-name clients can be read, renamed to a valid name, or deleted using the query-parameter /get, /update and /del aliases. Fields the server fills in when they are omitted — a valid value sent by the caller is never overwritten. Re-adding an email that already exists, with its stored `subId`, reuses the stored `id`, `password`, `auth` and `secret` instead of minting new ones, so the identity stays in sync across its inbounds.\n\n- **VLESS / VMess** — `id`, a fresh UUID\n- **Trojan** — `password`\n- **Shadowsocks** — `password`. On a `2022-blake3-*` inbound a supplied password that does not base64-decode to the key length of the cipher (16 or 32 bytes) is replaced by a generated key and the call still succeeds, so read the client back if you did not let the server pick. Legacy ciphers keep any non-empty password\n- **Hysteria** — `auth`\n- **mtproto** — `secret`, a FakeTLS secret derived from the fronting domain of the inbound, or from `www.cloudflare.com` when it has none\n- **WireGuard** — `privateKey` and `publicKey` when both are blank, or `publicKey` alone when only a `privateKey` was sent, plus `allowedIPs`: one free `/32` taken from the /24 the existing peers of that inbound already sit in, or from `10.0.0.0/24` when it has none\n\nAccepted on the same body but never generated: `preSharedKey` and `keepAlive` (WireGuard), `adTag` (mtproto).\n\nWireGuard is the only one of these that can fail. Allocation widens the search to the containing /16 before giving up with `inbound <id>: wireguard: no free address available in <scope>`, and an `allowedIPs` supplied by the caller is validated instead of allocated: `inbound <id>: wireguard: allowedIPs entry <entry> overlaps <address> used by another client` when its range overlaps an address or prefix a different client of that same inbound holds, or `... used by a client on <inbound>` when the holder sits on another WireGuard or AmneziaWG inbound. Ranges are compared, not strings, so `10.0.0.9/24` collides with `10.0.0.5/32`; a `/0` entry collides with every address of its family another client holds, and only a `0.0.0.0/0` or `::/0` default route that is already stored (legacy peers) keeps nobody out. Allocation likewise skips every address inside a prefix another client holds. The same validation runs on POST /panel/api/clients/{email}/attach, where a client that already carries an address brings it along.\n\nAn `inboundIds` entry that names no existing inbound rejects the whole call before anything is written. Past that, the inbounds are applied concurrently and independently: one that fails no longer stops the others, so a `success:false` response can still have created the client on the rest. Every error names the inbound it came from (`inbound 7: <message>`), and several failures are reported together, one per line. `limitHwid` is applied only when every inbound succeeded, so re-run the call after fixing the failure.':
      '客户端邮箱不能恰好为 `.` 或 `..`。现有保留名称客户端可通过 /get、/update 和 /del 的查询参数别名读取、重命名为有效名称或删除。省略字段时服务器会补齐，但不会覆盖调用方提供的有效值。若重新添加已存在的邮箱并提供其已存储的 `subId`，则复用原有 `id`、`password`、`auth` 和 `secret`，保持各入站中的身份一致。\n\n- **VLESS / VMess** — `id`：新 UUID\n- **Trojan** — `password`\n- **Shadowsocks** — `password`。对于 `2022-blake3-*` 入站，若提供的密码无法 Base64 解码为该 cipher 所需的密钥长度（16 或 32 字节），服务器会替换为生成的密钥，但请求仍成功；若未让服务器生成密钥，请读取客户端记录以获取实际值。旧版 cipher 会保留任意非空密码。\n- **Hysteria** — `auth`\n- **mtproto** — `secret`：根据入站前置域名生成 FakeTLS secret；若未设置前置域名，则使用 `www.cloudflare.com`。\n- **WireGuard** — `privateKey` 和 `publicKey` 均为空时生成两者；仅提供 `privateKey` 时生成 `publicKey`。同时分配一个空闲 `allowedIPs` `/32`，优先使用该入站现有 peer 所在的 /24 网段；没有现有 peer 时使用 `10.0.0.0/24`。\n\n同一请求体还接受但不会自动生成：WireGuard 的 `preSharedKey` 和 `keepAlive`，以及 mtproto 的 `adTag`。\n\n这些协议中只有 WireGuard 可能失败。地址分配会将搜索范围扩大到所属 /16，耗尽后返回 `inbound <id>: wireguard: no free address available in <scope>`。调用方提供的 `allowedIPs` 会经过验证而非重新分配：若其网段与同一入站其他客户端持有的地址或前缀重叠，会报告冲突；若占用者位于其他 WireGuard 或 AmneziaWG 入站，则错误会指出对应入站。比较基于网段而不是字符串，例如 `10.0.0.9/24` 与 `10.0.0.5/32` 冲突。`/0` 会与同地址族的所有其他客户端地址冲突；仅当存储中已有 `0.0.0.0/0` 或 `::/0` 默认路由（旧版 peer）时，该路由才不会阻止任何人。分配地址时也会跳过其他客户端前缀内的所有地址。POST /panel/api/clients/{email}/attach 同样执行此验证；客户端已有地址会随之带入。\n\n若 `inboundIds` 中有不存在的入站，请求会在写入前整体拒绝。之后，各入站会并发、独立处理：某个入站失败不会阻止其他入站，因此 `success:false` 仍可能表示客户端已在其他入站创建。每条错误都会注明来源入站（`inbound 7: <message>`），多项错误逐行返回。只有所有入站均成功时才应用 `limitHwid`；修复失败后请重新调用。',
    'Uses the same calendar and catch-up calculation as auto-renew in the panel timezone. resetWeekday is 1 (Monday) to 7 (Sunday), 0 disables weekly mode; it cannot be combined with positive reset or resetDay. Existing resetDay takes precedence over reset. With expiryTime=0, calendar modes suggest a first cutoff but do not activate renewal. Negative expiryTime waits for first-use activation. resetMax and resetCount simulate the existing per-period allowance limit; the preview is informational and does not reserve an allowance or guarantee node availability.':
      '使用与面板时区自动续期相同的日历和补算逻辑。resetWeekday 为 1（星期一）至 7（星期日），0 表示禁用每周模式；不能与正数 reset 或 resetDay 同时使用。已有 resetDay 时优先于 reset。expiryTime=0 时，日历模式会建议首次截止时间，但不会启用续期。负 expiryTime 表示等待首次使用后激活。resetMax 和 resetCount 用于模拟现有的每周期配额；预览仅供参考，不会预留配额，也不保证节点可用。',
    'An omitted `flow` leaves every attached inbound on its own flow. Send `"reverse": null` to remove the reverse tag. Credentials (`id`, `password`, `auth`, `secret`, `subId`) and WireGuard/AmneziaWG `allowedIPs` are never cleared: an empty value keeps the stored one. The inbounds are applied concurrently and independently: one that fails no longer stops the others. Every inbound error names the inbound it came from (`inbound 7: <message>`), and several failures are reported together, one per line. So a `success:false` response can still have applied the edit to the remaining inbounds. The client record is written after the inbounds, so a failure there is reported without an `inbound <id>:` prefix and leaves the inbound edits in place.':
      '省略 `flow` 时，各关联入站保留自己的 flow。发送 `"reverse": null` 可移除 reverse tag。凭据（`id`、`password`、`auth`、`secret`、`subId`）及 WireGuard/AmneziaWG 的 `allowedIPs` 不会被清除：传空值会保留已存值。各入站会并发、独立应用；一个失败不会阻止其他入站。每条入站错误都会标明来源（`inbound 7: <message>`），多项错误逐行返回。因此 `success:false` 时，其他入站仍可能已应用修改。客户端记录在入站处理后写入；若该步骤失败，错误不带 `inbound <id>:` 前缀，且已应用的入站修改会保留。',
    'Query-parameter alias for the path endpoint. Use email=. or email=.. to manage legacy reserved names without URL dot-segment normalization. An omitted `flow` leaves every attached inbound on its own flow. Send `"reverse": null` to remove the reverse tag. Credentials (`id`, `password`, `auth`, `secret`, `subId`) and WireGuard/AmneziaWG `allowedIPs` are never cleared: an empty value keeps the stored one. The inbounds are applied concurrently and independently: one that fails no longer stops the others. Every inbound error names the inbound it came from (`inbound 7: <message>`), and several failures are reported together, one per line. So a `success:false` response can still have applied the edit to the remaining inbounds. The client record is written after the inbounds, so a failure there is reported without an `inbound <id>:` prefix and leaves the inbound edits in place.':
      '路径接口的查询参数别名。使用 email=. 或 email=.. 可管理旧版保留名称，避免 URL 点段规范化。省略 `flow` 时，各关联入站保留自己的 flow。发送 `"reverse": null` 可移除 reverse tag。凭据（`id`、`password`、`auth`、`secret`、`subId`）及 WireGuard/AmneziaWG 的 `allowedIPs` 不会被清除：传空值会保留已存值。各入站会并发、独立应用；一个失败不会阻止其他入站。每条入站错误都会标明来源（`inbound 7: <message>`），多项错误逐行返回。因此 `success:false` 时，其他入站仍可能已应用修改。客户端记录在入站处理后写入；若该步骤失败，错误不带 `inbound <id>:` 前缀，且已应用的入站修改会保留。',
    'The inbounds are applied concurrently and independently: one that fails no longer stops the others. Every inbound error names the inbound it came from (`inbound 7: <message>`), and several failures are reported together, one per line. So a `success:false` response can still have removed the client from the remaining inbounds; the client record is kept in that case, so re-running the call retries exactly the leftovers. The record and traffic rows are dropped after the inbounds, so a failure there is reported without an `inbound <id>:` prefix and leaves the client already removed from every inbound.':
      '各入站会并发、独立处理；一个失败不会阻止其他入站。每条错误都会标明来源入站（`inbound 7: <message>`），多项错误逐行返回。因此 `success:false` 时，客户端仍可能已从其他入站移除；此时客户端记录会保留，重试可继续处理剩余项。只有入站处理完成后才删除客户端记录和流量行；若该步骤失败，错误不带 `inbound <id>:` 前缀，但客户端已从所有入站移除。',
    'Query-parameter alias for the path endpoint. Use email=. or email=.. to manage legacy reserved names without URL dot-segment normalization. The inbounds are applied concurrently and independently: one that fails no longer stops the others. Every inbound error names the inbound it came from (`inbound 7: <message>`), and several failures are reported together, one per line. So a `success:false` response can still have removed the client from the remaining inbounds; the client record is kept in that case, so re-running the call retries exactly the leftovers. The record and traffic rows are dropped after the inbounds, so a failure there is reported without an `inbound <id>:` prefix and leaves the client already removed from every inbound.':
      '路径接口的查询参数别名。使用 email=. 或 email=.. 可管理旧版保留名称，避免 URL 点段规范化。各入站会并发、独立处理；一个失败不会阻止其他入站。每条错误都会标明来源入站（`inbound 7: <message>`），多项错误逐行返回。因此 `success:false` 时，客户端仍可能已从其他入站移除；此时客户端记录会保留，重试可继续处理剩余项。只有入站处理完成后才删除客户端记录和流量行；若该步骤失败，错误不带 `inbound <id>:` 前缀，但客户端已从所有入站移除。',
    'Requires the authenticated node push header and the binding returned by GET /clients/get. Replays retain the original record ID. Record ID zero requests absence verification only.':
      '需要已认证的节点推送请求头，以及 GET /clients/get 返回的绑定信息。重放请求会保留原记录 ID；记录 ID 为 0 时仅验证记录不存在。',
    'A WireGuard client brings its stored `allowedIPs` into the new inbound instead of being given a fresh address, so the call fails with `inbound <id>: wireguard: allowedIPs entry <entry> overlaps <address> used by another client` when its range overlaps an address or prefix a different client of the target inbound holds. Free the address on that inbound first — see POST /panel/api/clients/add for the full rule. Inbounds are applied independently, so the remaining ones are still attached and a `success:false` response can be partial.':
      'WireGuard 客户端会将已存的 `allowedIPs` 带入新入站，而不是分配新地址。如果其范围与目标入站其他客户端持有的地址或前缀重叠，请求会返回 `inbound <id>: wireguard: allowedIPs entry <entry> overlaps <address> used by another client`。请先释放该入站上的地址；完整规则参见 POST /panel/api/clients/add。各入站独立处理，因此其他入站仍会继续关联，`success:false` 也可能表示部分成功。',
    'The inbounds are applied concurrently and independently: one that fails no longer stops the others. Every inbound error names the inbound it came from (`inbound 7: <message>`), and several failures are reported together, one per line. So a `success:false` response can still have detached the remaining inbounds. Detach writes nothing beyond the inbounds, so every error carries the prefix.':
      '各入站会并发、独立处理；一个失败不会阻止其他入站。每条错误都会标明来源入站（`inbound 7: <message>`），多项错误逐行返回。因此 `success:false` 时，其他入站仍可能已解除关联。解除关联操作只修改入站，所以所有错误都会带有入站前缀。',
    "Full replacement list; the server replaces all rows. Each row supports { kind, value, remark, enable, expiryTime, namePrefix }. kind=link: value must be a supported share link such as vless://, vmess://, trojan://, ss://, hysteria2://, or wireguard://, and remark overrides the exported node name. kind=subscription: value must be an http(s) subscription URL, and namePrefix is prepended to fetched node names. Omit enable to default true; enable=false or an expired expiryTime keeps the row saved but excludes it from generated subscriptions. expiryTime is a unix millisecond timestamp where 0 means no link-specific expiry; the owning client's enabled state and expiry still apply. A negative value is rejected. Rows are matched by kind+value across saves, so id is ignored on write. lastFetchAt and lastFetchError are read-only status fields returned by GET.":
      '完整替换列表；服务器会替换所有记录。每项支持 { kind, value, remark, enable, expiryTime, namePrefix }。kind=link 时，value 必须是受支持的分享链接（如 vless://、vmess://、trojan://、ss://、hysteria2:// 或 wireguard://），remark 会覆盖导出的节点名称。kind=subscription 时，value 必须是 http(s) 订阅 URL，namePrefix 会添加到获取的节点名称前。省略 enable 默认为 true；enable=false 或 expiryTime 已过期时，记录保留但不输出到生成的订阅。expiryTime 为 Unix 毫秒时间戳，0 表示链接本身不过期；所属客户端的启用状态和到期时间仍然生效。负值会被拒绝。保存时按 kind+value 匹配记录，因此写入时忽略 id。lastFetchAt 和 lastFetchError 是 GET 返回的只读状态字段。',
    'The original credentials remain the primary device. Additional devices share their parent client email, traffic quota, expiry and enable state. Keep each device configuration on one device. Device-specific subscriptions use the existing subscription URL with the wgDevice query parameter set to the device ID.':
      '原凭据仍作为主设备。附加设备与父客户端共用邮箱、流量配额、到期时间和启用状态。每份设备配置应仅用于一台设备。设备专属订阅使用现有订阅 URL，并通过 wgDevice 查询参数指定设备 ID。',
    'Keys are generated once and each inbound allocates an available tunnel address. All inbounds commit together. The default limit is 5 devices including primary.':
      '密钥只生成一次，每个入站分别分配可用隧道地址。所有入站作为一个整体提交。默认上限为 5 台设备，包含主设备。',
    'Device name with 1 to 64 characters on one line.': '设备名称须为单行，长度为 1 至 64 个字符。',
    'The limit includes primary and disabled devices. Choose 1 to 32. Values below the current device count are rejected.':
      '上限包含主设备和已禁用设备。可设为 1 至 32；低于当前设备数的值会被拒绝。',
    'Maximum device count including primary.': '设备数量上限，包含主设备。',
    'The primary device is managed through the parent client. Disabled additional devices retain their reserved addresses.':
      '主设备通过父客户端管理。已禁用的附加设备仍保留其预留地址。',
    'Additional device UUID.': '附加设备 UUID。',
    'New device name.': '新设备名称。',
    'Whether the device can connect.': '设备是否可以连接。',
    'The device is removed from every attached WireGuard inbound. Its previously downloaded configuration loses access after the configuration is applied.':
      '从所有已关联的 WireGuard 入站中移除此设备。配置应用后，该设备之前下载的配置将无法继续访问。',
    'Optional readable prefix. The panel adds a random suffix.':
      '可选的易读前缀；面板会追加随机后缀。',
    'Send one of emails, inboundId, or selection with the target group. Emails and inboundId can create the group. A picker selection targets an existing group and excludes current members. Explicit selections use clientIds. Frozen selections use scopeToken, the original search and up to 1,000 excludedClientIds. A stale selection makes no changes.':
      '指定目标分组，并提供 emails、inboundId 或 selection 之一。emails 和 inboundId 可创建分组。选择器 selection 针对现有分组并排除当前成员。显式选择使用 clientIds；冻结选择使用 scopeToken、原始搜索条件和最多 1,000 个 excludedClientIds。选择已过期时不会进行更改。',
    'Explicit selections use clientIds. Frozen selections use scopeToken, the original search and up to 1,000 excludedClientIds. Only members of the selected group are eligible. A stale selection makes no changes.':
      '显式选择使用 clientIds；冻结选择使用 scopeToken、原始搜索条件和最多 1,000 个 excludedClientIds。仅所选分组的成员符合条件。选择已过期时不会进行更改。',
    'Emails of existing clients to attach. Omit when using selection.':
      '要关联的现有客户端邮箱；使用 selection 时省略。',
    'Either {mode: "explicit", clientIds, sourceId?} or {mode: "allMatching", scopeToken, excludedClientIds?, search?, group?, sourceId?}.':
      '使用 {mode: "explicit", clientIds, sourceId?} 或 {mode: "allMatching", scopeToken, excludedClientIds?, search?, group?, sourceId?}。',
    'Target inbound IDs to attach every client to.': '要将所有客户端关联到的目标入站 ID。',
    'Job ID returned by the scoped bulkAttach request.': '范围批量关联请求返回的任务 ID。',
    'Source inbound ID.': '源入站 ID。',
    'Email or comment substring.': '邮箱或备注子字符串。',
    'Token from the freeze endpoint.': '冻结接口返回的令牌。',
    'Emails of existing clients to detach. Use either emails or selection.':
      '要解除关联的现有客户端邮箱；emails 和 selection 二选一。',
    'Explicit IDs or a frozen scope with exclusions.': '显式 ID，或带排除项的冻结范围。',
    'UUID required for scoped requests. Retries are idempotent while job history is retained.':
      '范围请求必需的 UUID。任务历史保留期间，重试具有幂等性。',
    'Inbound IDs to detach the clients from.': '要解除客户端关联的入站 ID。',
    'Job ID returned by bulkDetach.': 'bulkDetach 返回的任务 ID。',
    'Group name (URL-encoded).': '分组名称（需进行 URL 编码）。',
    'Add mode excludes current members. Remove mode selects current members. Links mode selects members with a subscription ID. Search matches email, comment and group. freeze=true returns only the matching count, a scope token and the maximum ID for an add or remove selection. For subsequent pages, send maxId and scopeSearch to mark rows inside the frozen filter.':
      'add 模式排除当前成员；remove 模式选择当前成员；links 模式选择具有订阅 ID 的成员。搜索匹配 email、comment 和 group。add 或 remove 模式下，freeze=true 仅返回匹配数量、范围令牌和最大 ID。后续分页可传入 maxId 和 scopeSearch，以标记冻结筛选范围内的记录。',
    'Group name.': '分组名称。',
    'Complete subscription link export.': '完整的订阅链接导出内容。',
    'Missing group or subscriptions disabled.': '缺少分组，或订阅功能已禁用。',
    'Device id, from the list endpoint.': '设备 ID，取自列表接口。',
    'true to block the device, false to unblock it.': 'true 表示封禁设备，false 表示解除封禁。',
    'Manage remote Huzf panels acting as nodes for a central panel. All endpoints under /panel/api/nodes.':
      '管理作为中心面板节点的远程 Huzf 面板。端点均位于 /panel/api/nodes 下。',
    'Per-inbound override endpoints. Each enabled host renders one extra subscription link/proxy with its own address/port/TLS, superseding the legacy externalProxy array. All endpoints under /panel/api/hosts.':
      '管理每个入站的主机覆盖设置。每个启用的主机会生成一个额外的订阅链接或代理，并使用独立的地址、端口和 TLS 设置，取代旧版 externalProxy 数组。端点均位于 /panel/api/hosts 下。',
    'Spare targets per REALITY inbound. Every 10 minutes the panel checks each watched target from this server; after 3 failed checks in a row, an inbound with auto switch on moves to the first spare that passes the same check and a real REALITY connection through a throwaway Xray server and client. Inbounds on nodes, and targets on this machine or the LAN (a bare port, a unix socket, a private address), are not checked.':
      '管理每个 REALITY 入站的备用目标。面板每 10 分钟从此服务器检查受监控目标；连续 3 次失败后，启用了自动切换的入站会切换到首个通过相同检查及真实 REALITY 连接测试的备用目标（测试使用临时 Xray 服务器和客户端）。节点上的入站以及本机或局域网目标（裸端口、Unix socket、私有地址）不会被检查。',
    'Operations that interact with the configured Telegram bot.':
      '与已配置的 Telegram bot 交互的操作。',
    'Model Context Protocol endpoint for AI agents (Claude, Cursor, VS Code). Point an MCP client at this URL with an admin Bearer token; restricted token scopes are refused.':
      '供 AI 代理（Claude、Cursor、VS Code）使用的 Model Context Protocol 端点。MCP 客户端使用 admin Bearer 令牌连接此 URL；受限令牌 scope 会被拒绝。',
    'Panel configuration and user credentials. All endpoints live under /panel/api/setting and require a logged-in session or Bearer token.':
      '管理面板配置和用户凭据。所有端点位于 /panel/api/setting 下，需要已登录会话或 Bearer 令牌。',
    'The answer names the listener that took the call (port, tls) and the one the restarted panel opens (nextPort, nextTls), with HUZF_PORT and an unloadable certificate pair already applied. A client reaching the panel through a proxy or a port mapping compares port and tls with the address it used, and follows a change only where they match.':
      '响应会给出接收请求的监听器（port、tls）以及重启后面板打开的监听器（nextPort、nextTls）；此时 HUZF_PORT 和可加载的证书对已生效。经代理或端口映射访问的客户端会将 port 和 tls 与当前访问地址进行比较，仅在匹配时跟随变更。',
    'Manage scoped Bearer tokens for programmatic auth. admin grants the full panel API; monitor is read-only for status and metrics; node-sync manages node configuration without panel updates; node-admin adds panel self-update to node-sync. Tokens may expire and are stored as SHA-256 hashes. The plaintext is returned only once at creation.':
      '管理程序化认证用的带范围 Bearer 令牌。admin 拥有完整面板 API 权限；monitor 只读状态和指标；node-sync 可管理节点配置但不能更新面板；node-admin 在 node-sync 权限基础上可启动面板自更新。令牌可设置过期时间，并以 SHA-256 哈希存储；明文仅在创建时返回一次。',
    'Xray configuration template, outbound management, Warp/Nord/PIA integration, and config testing. All endpoints under /panel/api/xray.':
      '管理 Xray 配置模板、outbound、Warp/Nord/PIA 集成及配置测试。端点均位于 /panel/api/xray 下。',
    'data — return Warp stats. del — delete Warp data. config — return current config. reg — register (sends keys). regMasque — register a separate device enrolled for MASQUE and return its warp key pair, addresses and endpoint. changeIp — rotate the endpoint. license — set a Warp+ key. interval — set automatic rotation in hours.':
      'data：返回 Warp 统计；del：删除 Warp 数据；config：返回当前配置；reg：注册（提交密钥）；regMasque：注册单独的 MASQUE 设备并返回其 Warp 密钥对、地址和端点；changeIp：轮换端点；license：设置 Warp+ 密钥；interval：设置自动轮换间隔（小时）。',
    'countries — list available countries. servers — list servers in a country (sends countryId). reg — get NordVPN credentials (sends token). setKey — store NordVPN API key (sends key). data — return current NordVPN connection data. del — delete NordVPN data.':
      'countries：列出可用国家；servers：列出某国家的服务器（提交 countryId）；reg：获取 NordVPN 凭据（提交 token）；setKey：保存 NordVPN API key（提交 key）；data：返回当前 NordVPN 连接数据；del：删除 NordVPN 数据。',
    'countries — list available countries from the signed PIA server list. servers — list regions and WireGuard servers in a country (sends countryCode). reg — sign in with a PIA username and password (sends username, password). data — return the signed-in account hint. del — delete stored PIA credentials. addKey — register a WireGuard key with the selected server (sends hostname) and return fields to build the outbound.':
      'countries：从签名的 PIA 服务器列表中获取可用国家；servers：列出某国家的区域和 WireGuard 服务器（提交 countryCode）；reg：使用 PIA 用户名和密码登录（提交 username、password）；data：返回已登录账户提示；del：删除已存 PIA 凭据；addKey：向所选服务器注册 WireGuard key（提交 hostname），并返回构建 outbound 所需字段。',
    '"tcp" for a fast dial-only probe (parallel-safe), "real" for a real-delay probe whose delay is the full request time including tunnel establishment. Default/empty uses a full HTTP probe reporting the warm per-request round-trip. Both HTTP variants run through a temp xray instance.':
      '"tcp" 表示快速的纯拨号探测（可并行）；"real" 表示真实延迟探测，延迟为包含隧道建立在内的完整请求耗时。默认或空值使用完整 HTTP 探测，报告连接预热后的单次请求往返时间。两种 HTTP 模式均通过临时 Xray 实例运行。',
    '"tcp" for fast dial-only probes (UDP-transport outbounds are still probed over HTTP), "real" for real-delay probes whose delay is the full request time including tunnel establishment. Default/empty routes an HTTP request through each outbound and reports the warm per-request round-trip.':
      '"tcp" 表示快速纯拨号探测（UDP 传输的 outbound 仍通过 HTTP 探测）；"real" 表示真实延迟探测，延迟包含隧道建立的完整请求时间。默认或空值会通过每个 outbound 发送 HTTP 请求，并报告连接预热后的单次往返时间。',
    'Outbound tag to force; it must exist in the running config. Empty clears the override and returns control to the strategy.':
      '要强制选择的 outbound tag；该 tag 必须存在于运行配置中。空值会清除覆盖并恢复由策略选择。',
    '"tcp" (default) or "udp".': '"tcp"（默认）或 "udp"。',
    '"ip" to parse the tokens as IP rules (geoip:, ext-ip:, leading !). Anything else parses them as domain rules (geosite:, ext-site:).':
      '设为 "ip" 时将 token 解析为 IP 规则（geoip:、ext-ip:、前缀 !）；其他值则按域名规则解析（geosite:、ext-site:）。',
    'Client-side balancers for the JSON subscription: each enabled balancer is emitted as one extra config document whose members are the proxy outbounds of the selected inbounds (routing.balancers + burstObservatory). Managed in Settings → Sub Balancers.':
      '为 JSON 订阅提供客户端侧负载均衡器：每个启用的负载均衡器都会作为额外配置文档输出，其成员是所选入站的代理 outbound（routing.balancers + burstObservatory）。在“设置 → 订阅负载均衡器”中管理。',
    'Each balancer carries a problems[] array of diagnostic advisories: unknown_inbound, disabled_inbound, json_incapable_protocol, inbound_without_clients, hosts_excluded_from_json, no_members. Advisories never change the emitted config — a balancer with no resolvable member is still omitted from the JSON subscription. sort_order asc, id asc.':
      '每个负载均衡器包含 problems[] 诊断提示数组，可能包括 unknown_inbound、disabled_inbound、json_incapable_protocol、inbound_without_clients、hosts_excluded_from_json 和 no_members。提示不会改变输出配置；无法解析出成员的负载均衡器仍会从 JSON 订阅中省略。按 sort_order 升序、再按 id 升序排列。',
    'A separate HTTP/HTTPS server that serves proxy subscription links (standard, JSON, and Clash) to clients. The server listens on its own port (default 2096) and is configured in Settings → Subscription. Fresh panels generate random path prefixes for each format; all paths remain configurable. Every subscription endpoint sets response headers for client apps to read traffic/expiry info.':
      '独立的 HTTP/HTTPS 服务器，用于向客户端提供代理订阅链接（标准格式、JSON 和 Clash）。服务器监听独立端口（默认 2096），并在“设置 → 订阅”中配置。新面板会为每种格式生成随机路径前缀，所有路径均可配置。每个订阅端点都会设置响应头，供客户端应用读取流量和到期信息。',
    'Responds with the bare HwidSlotStatus object, not the <code>{success,msg,obj}</code> panel envelope, like the other subscription-server routes. With no HWID limit configured, <code>active</code> is false and every counter is 0.':
      '与其他订阅服务器路由相同，此接口直接返回 HwidSlotStatus 对象，而不是面板的 <code>{success,msg,obj}</code> 包装结构。未配置 HWID 限制时，<code>active</code> 为 false，所有计数均为 0。',
    'Device-slot counters for the subscription.': '此订阅的设备名额计数。',
    'Headers match GET; no response body.': '响应头与 GET 相同；无响应正文。',
    'Real-time status updates via WebSocket. Connect once at <code>ws://<panel>/ws</code> to receive a stream of JSON messages without polling. Requires an authenticated session cookie (Bearer token auth is not supported). Each message has a <code>type</code> field that identifies the payload shape.':
      '通过 WebSocket 实时推送状态更新。连接至 <code>ws://<panel>/ws</code> 一次即可接收 JSON 消息流，无需轮询。需要已认证的会话 Cookie（不支持 Bearer token 认证）。每条消息都包含用于标识负载结构的 <code>type</code> 字段。',
  },
  descriptions: {
    'GET /panel/api/inbounds/catalog': '列出当前用户入站的元数据，供远程 ID 查找和协调使用。',
    'GET /panel/api/inbounds/:id/info': '获取入站详情及兼容客户端，或分页读取隧道 peer。',
    'GET /panel/api/inbounds/:id/peerExport': '以 NDJSON 流导出隧道 peer，所有分页来自同一快照。',
    'POST /panel/api/inbounds/:id/guardedRemark':
      '协调节点删除期间的入站备注更新，不更改客户端关联或运行中的 core。',
    'GET /panel/api/clients/get': '通过邮箱查询参数获取客户端记录，支持旧版保留名称。',
    'GET /panel/api/clients/get/subId/:subId': '按订阅 ID 查询客户端；结果可能包含多个客户端。',
    'POST /panel/api/clients/renewalPreview': '预览自动续期时间，不保存变更或重置计数。',
    'DELETE /panel/api/clients/del': '根据节点推送识别的接收端记录删除客户端。',
    'GET /panel/api/clients/wireguardDevices': '列出客户端的 WireGuard 设备及其入站地址。',
    'POST /panel/api/clients/wireguardDevices': '在客户端关联的 WireGuard 入站上创建设备。',
    'PUT /panel/api/clients/wireguardDevices/limit': '设置 WireGuard 设备数量上限。',
    'PATCH /panel/api/clients/wireguardDevices/:deviceId': '更新 WireGuard 设备名称或启用状态。',
    'DELETE /panel/api/clients/wireguardDevices/:deviceId': '删除附加 WireGuard 设备并释放地址。',
    'POST /panel/api/clients/groups/bulkAdd': '批量将客户端加入分组并更新关联入站配置。',
    'POST /panel/api/clients/groups/bulkRemove': '批量清除客户端分组归属，但保留客户端记录。',
    'GET /panel/api/clients/groups/clientPage':
      '分页读取分组客户端候选项或成员，支持搜索和冻结范围。',
    'POST /panel/api/setting/restartPanel': '延迟 3 秒重启面板进程；连接会短暂中断。',
    'GET /panel/api/sub-balancers': '按排序顺序列出订阅负载均衡器及诊断提示。',
    'GET /{subPath}:subid/hwid-status': '只读返回订阅的 HWID 设备名额统计。',
    'POST /panel/api/clients/add':
      '客户端邮箱不能恰好为 `.` 或 `..`。旧版保留名称客户端可通过 /get、/update 和 /del 查询参数别名读取、重命名或删除。服务器仅在字段省略时生成值，不会覆盖调用方提交的有效值。以已有 subId 重建同一邮箱时，会复用已存 id、password、auth 和 secret，维持各入站的身份一致。\n\n服务器按协议生成必要凭据：VLESS/VMess 使用 UUID，Trojan 使用 password，Hysteria 使用 auth，mtproto 使用基于入站前置域名的 FakeTLS secret，WireGuard 会生成密钥并分配空闲地址。Shadowsocks 2022 cipher 的密码会校验密钥长度，不符合时自动生成。WireGuard 地址冲突会在同一入站和其他 WireGuard/AmneziaWG 入站间检查；错误会指出入站及冲突地址。\n\n请求中的入站 ID 若有不存在项，会在写入前拒绝整个请求。之后各入站独立并发处理；单个失败不会中止其他项，因此失败响应可能仍已在部分入站创建客户端。每条错误会注明入站 ID。只有所有入站都成功时才应用 limitHwid。节点托管入站的结果还包含 nodeResults 和 nodePending；外层 success 表示本地保存结果。',
    'POST /panel/api/clients/update/:email':
      '省略 flow 时，所有关联入站保留各自 flow。发送 {reverse: null} 可移除 reverse tag。凭据（id、password、auth、secret、subId）和 WireGuard/AmneziaWG 的 allowedIPs 不会清除，空值会保留已存数据。各入站并发、独立应用；一处失败不会阻止其他入站。错误包含来源入站。客户端记录在入站写入后保存，因此若客户端记录保存失败，已应用的入站修改仍会保留。节点托管结果可能包含 nodeResults 和 nodePending。',
    'POST /panel/api/clients/update':
      '这是按 email 查询参数调用的更新别名；email=. 或 email=.. 可管理旧版保留名称，避免 URL 点段规范化。省略 flow 时，各入站保留自身 flow；发送 {reverse: null} 可清除 reverse tag。凭据和 WireGuard/AmneziaWG allowedIPs 传空值不会清除已存值。各入站独立并发更新，部分失败时其余入站可能已更新。',
    'POST /panel/api/clients/del/:email':
      '各入站并发、独立删除客户端；一处失败不会阻止其他入站。失败会注明来源入站，且客户端记录会保留，以便重试时只处理失败项。入站处理完成后才删除客户端记录和流量记录；若后续数据库操作失败，错误不带入站前缀，但客户端可能已从所有入站移除。节点托管入站可能返回 nodeResults 和 nodePending。',
    'POST /panel/api/clients/del':
      '这是按 email 查询参数调用的删除别名；email=. 或 email=.. 可管理旧版保留名称，避免 URL 点段规范化。各入站独立并发删除客户端，失败不会停止其他入站；失败的入站会标注 ID，客户端记录会保留以便重试。',
    'POST /panel/api/clients/:email/attach':
      'WireGuard 客户端关联至新入站时会沿用原 allowedIPs，而不是分配新地址。如果该网段与目标入站其他客户端地址冲突，操作会失败并指出冲突地址。请先释放地址；详细冲突规则参见 POST /panel/api/clients/add。各入站独立处理，因此响应可能部分成功。',
    'POST /panel/api/clients/:email/detach':
      '各入站独立并发解除关联；单个失败不会停止其他入站。错误会标明入站 ID，部分失败时其他入站可能已解除关联。此操作只修改入站关联，不删除客户端记录。',
    'POST /panel/api/clients/bulkAdjust':
      '节点托管客户端的结果可能附带 nodeResults 和 nodePending，以及批量统计和逐邮箱结果。可按邮箱明确选择，或按服务端解析的分组选择。对分组进行删除时，可使用 clientPage 返回的未筛选 remove scopeToken 检测成员变化；操作期间离开范围的客户端会跳过。响应包含 skippedCount 和最多 20 条跳过样例。',
    'POST /panel/api/clients/bulkEnable':
      '节点托管客户端的结果可能附带 nodeResults 和 nodePending，以及批量统计和逐邮箱结果。节点直接确认但仍有下游任务待处理时，批次仍会继续。',
    'POST /panel/api/clients/bulkDisable':
      '节点托管客户端的结果可能附带 nodeResults 和 nodePending，以及批量统计和逐邮箱结果。节点直接确认但仍有下游任务待处理时，批次仍会继续。',
    'POST /panel/api/clients/bulkDel':
      '节点托管客户端的结果可能附带 nodeResults 和 nodePending，以及批量统计和逐邮箱结果。按分组删除时，可使用 clientPage 返回的未筛选 remove scopeToken，在执行计划前检查成员是否过期；操作期间离开范围的客户端会跳过。',
    'POST /panel/api/clients/bulkCreate':
      '节点托管客户端的结果可能附带 nodeResults 和 nodePending，以及批量统计和逐邮箱结果。节点直接确认但仍有下游任务待处理时，批次仍会继续。',
    'POST /panel/api/clients/bulkAttach':
      '节点托管客户端的结果可能附带 nodeResults 和 nodePending，以及批量统计和逐邮箱结果。节点直接确认但仍有下游任务待处理时，批次仍会继续。',
    'POST /panel/api/clients/bulkDetach':
      '节点托管客户端的结果可能附带 nodeResults 和 nodePending，以及批量统计和逐邮箱结果。节点直接确认但仍有下游任务待处理时，批次仍会继续。',
  },
  operationSummaries: {
    'POST /login': '使用用户名和密码登录并获取会话 Cookie；Cookie 认证的 API 调用前必须先登录。',
    'POST /logout': '清除会话 Cookie；浏览器会话必须提供 CSRF 请求头。',
    'GET /csrf-token':
      '为当前会话生成 CSRF 令牌；浏览器在不安全请求中通过 X-CSRF-Token 请求头提交。Bearer 令牌请求可跳过。',
    'POST /getTwoFactorEnable': '查询面板是否启用了双因素认证，供登录页决定是否显示 OTP 输入框。',

    'GET /panel/api/inbounds/list':
      '列出当前用户的所有入站及其客户端流量统计；settings、streamSettings 和 sniffing 以嵌套 JSON 对象返回。',
    'POST /panel/api/inbounds/move/:id/preview':
      '检查已禁用入站的迁移，并返回端点、客户端数量和确认摘要。',
    'POST /panel/api/inbounds/move/:id/reserve':
      '使用已确认的预览摘要预留入站迁移；目标 ID 为 0 时表示主面板。',
    'GET /panel/api/inbounds/move/:id/status': '查询当前用户所拥有入站的最新迁移状态。',
    'POST /panel/api/inbounds/move/operation/:operation/start':
      '将已预留的迁移加入队列；迁移后的入站仍保持禁用。',
    'POST /panel/api/inbounds/move/operation/:operation/cancel':
      '取消预留，或在源端停止服务前安全中止迁移。',
    'POST /panel/api/inbounds/move/operation/:operation/recover':
      '检查绑定的参与方证据，并在不确定步骤得到验证后继续迁移。',
    'POST /panel/api/inbounds/move/enroll/:id':
      '使用已配置的节点管理员凭据，将本面板注册为所选节点上的迁移协调器。',
    'GET /panel/api/inboundMovePeer/identity': '内部节点协议：读取参与方 ID、实例标识和协议版本。',
    'POST /panel/api/inboundMovePeer/enroll': '内部节点协议：使用节点管理员凭据注册协调器。',
    'POST /panel/api/inboundMovePeer/preflight':
      '内部节点协议：检查已认证参与方是否可以暂存或释放入站。',
    'POST /panel/api/inboundMovePeer/reserve': '内部节点协议：将迁移绑定到确切的本地资源。',
    'POST /panel/api/inboundMovePeer/apply':
      '内部节点协议：应用一个已绑定且禁用的迁移步骤，并返回证据。',
    'POST /panel/api/inboundMovePeer/status': '内部节点协议：读取已认证操作的回执。',
    'POST /panel/api/inboundMovePeer/recoveryStatus':
      '内部节点协议：读取已认证的 epoch 和恢复证据。',
    'GET /panel/api/inbounds/trafficSnapshot':
      '内部节点同步 v1：每次轮询返回完整的本地原始计数器和在线状态；可传入上次验证的 revision 以省略未变化的结构。',
    'GET /panel/api/inbounds/list/slim':
      '以精简格式列出入站；客户端仅含 email、enable、comment，适用于列表页面。需要完整客户端数据时请获取 /get/:id。',
    'GET /panel/api/inbounds/catalog':
      '列出当前用户入站的元数据，包括 id、tag、remark、listen、protocol 和 port，供远程 ID 查找与协调使用。',
    'GET /panel/api/inbounds/options':
      '返回轻量级入站选择器数据，包括 tlsFlowCapable 和 Shadowsocks cipher；适用于下拉框和附加入站选择器。',
    'GET /panel/api/inbounds/amneziawgKernelReadiness':
      '检查主机是否可通过内核模块运行 AmneziaWG 入站，并返回就绪状态、阻碍代码和修复命令。',
    'GET /panel/api/inbounds/allLinks':
      '生成所有入站及客户端的协议 URL；使用订阅引擎应用客户端备注模板，供“导出所有入站链接”使用。',
    'GET /panel/api/inbounds/get/:id': '按数字 ID 获取单个入站。',
    'GET /panel/api/inbounds/:id/info':
      '获取入站信息及首个兼容客户端，或最多 50 个隧道 peer 的分页数据。',
    'GET /panel/api/inbounds/:id/peerExport':
      '以 NDJSON 流式导出 WireGuard 或 AmneziaWG peer 页面；所有页面来自同一数据快照。',
    'POST /panel/api/inbounds/add':
      '创建入站并提交完整配置；settings、streamSettings 和 sniffing 可使用嵌套 JSON 对象。',
    'POST /panel/api/inbounds/del/:id': '按 ID 删除入站及其关联的客户端统计记录。',
    'POST /panel/api/inbounds/bulkDel':
      '顺序批量删除入站；逐项报告失败并继续处理其他项，最多重启一次 Xray。',
    'POST /panel/api/inbounds/update/:id':
      '完整替换入站配置；保留已存客户端列表和 enable 状态，客户端应通过 clients API 管理。',
    'POST /panel/api/inbounds/setEnable/:id':
      '仅切换 enable 标志，无需序列化整个 settings JSON；适用于大型入站的界面开关。',
    'POST /panel/api/inbounds/:id/guardedRemark':
      '在待处理的节点删除期间协调独立入站的备注；仅更新备注，不修改客户端关联或运行中的 core。',
    'POST /panel/api/inbounds/:id/subSortIndex':
      '仅设置订阅排序位置；从存储中读取入站，避免并发编辑时覆盖旧客户端列表。',
    'POST /panel/api/inbounds/:id/resetTraffic':
      '将单个入站的上传和下载计数器清零，不影响客户端计数器。',
    'POST /panel/api/inbounds/:id/delAllClients':
      '移除单个入站关联的所有客户端并保留入站；操作不可撤销。',
    'POST /panel/api/inbounds/resetAllTraffics':
      '重置所有入站的上传和下载计数器；此操作会丢失流量统计历史。',
    'POST /panel/api/inbounds/import': '从 JSON 数据导入入站；请求使用表单编码，字段名为 data。',
    'POST /panel/api/inbounds/pushClientTraffics':
      '接收主面板按 GUID 汇总的客户端用量，存入仅用于界面展示和本地配额执行的侧表。',
    'GET /panel/api/inbounds/:id/fallbacks':
      '列出主 VLESS/Trojan TCP-TLS 入站的 fallback 规则及匹配条件。',
    'POST /panel/api/inbounds/:id/fallbacks':
      '完整替换主入站的 fallback 规则列表；非空列表要求 TCP + TLS/REALITY，并会重启 Xray。',

    'GET /panel/api/openapi.json':
      '以 OpenAPI 3 文档形式提供 API 描述，供生成客户端或导入 API 工具使用。',
    'GET /panel/api/server/status':
      '返回实时主机快照，包括 CPU、内存、磁盘、网络、负载、连接数和 Xray 状态。',
    'GET /panel/api/server/fail2banStatus':
      '报告当前主机是否可执行客户端 IP 限制，包含 Fail2ban 的启用、安装和可用状态。',
    'GET /panel/api/server/networkInterfaces':
      '列出网络接口名称并解析默认路由接口；不返回地址或硬件标识。',
    'GET /panel/api/server/cpuHistory/:bucket':
      '旧版聚合 CPU 历史接口；建议改用返回统一 {t, v} 格式的 /history/cpu/:bucket。',
    'GET /panel/api/server/history/:metric/:bucket':
      '获取单项系统指标的聚合时间序列，最多返回 60 个 {t, v} 样本。',
    'GET /panel/api/server/overviewHistory/:bucket':
      '一次获取所有概览图表的聚合历史，包括 CPU、内存、磁盘、网络和连接数。',
    'GET /panel/api/server/xrayMetricsState':
      '返回 Xray 运行时指标状态，包括 metrics 配置、正在更新的 expvar 键及当前快照值。',
    'GET /panel/api/server/xrayMetricsHistory/:metric/:bucket':
      '获取单项 Xray 运行时指标的聚合历史，最多返回 60 个 {t, v} 样本。',
    'GET /panel/api/server/xrayObservatory':
      '返回 Xray observatory 最新快照，包括各 outbound 的延迟、健康状态和最近探测时间。',
    'GET /panel/api/server/xrayObservatoryHistory/:tag/:bucket':
      '获取指定 outbound tag 的 observatory 探测时间序列，格式为 {t, v}。',
    'GET /panel/api/server/getXrayVersion': '列出此主机可安装的 Xray 二进制版本。',
    'GET /panel/api/server/getPanelUpdateInfo':
      '检查 Huzf 发布版本，或返回 Docker 宿主机更新服务的可用状态。',
    'GET /panel/api/server/getUpdateStatus':
      '返回最近一次面板自更新结果；可通过 runId 区分当前更新和旧结果。',
    'GET /panel/api/server/getConfigJson': '返回此主机当前运行的完整 Xray 配置。',
    'GET /panel/api/server/getDb':
      '将完整数据库备份作为附件流式返回；SQLite 返回 .db，PostgreSQL 返回 pg_dump 自定义格式 .dump。',
    'GET /panel/api/server/getMigration': '将跨数据库引擎迁移文件作为附件流式返回。',
    'GET /panel/api/server/getNewUUID': '生成新的 UUID v4，供客户端 ID 使用。',
    'GET /panel/api/server/getWebCertFiles':
      '返回本面板 Web TLS 证书和密钥路径，供主面板获取节点上实际存在的证书路径。',
    'GET /panel/api/server/descendants':
      '返回此面板管理的节点摘要，包括 GUID、父 GUID、名称、地址、状态和版本。',
    'GET /panel/api/server/getNewX25519Cert': '为 REALITY 生成新的 X25519 密钥对。',
    'GET /panel/api/server/getNewmldsa65': '生成新的 ML-DSA-65 密钥对，返回 {seed, verify}。',
    'GET /panel/api/server/getNewmlkem768': '生成新的 ML-KEM-768 密钥对，返回 {seed, client}。',
    'GET /panel/api/server/getNewVlessEnc':
      '生成 VLESS 加密认证选项，返回包含 id、label、encryption 和 decryption 的 auths 数组。',
    'POST /panel/api/server/stopXrayService': '停止 Xray 二进制进程；所有代理立即离线。',
    'POST /panel/api/server/restartXrayService':
      '使用当前配置重新加载 Xray；结构性入站或路由变更后通常需要执行。',
    'POST /panel/api/server/installXray/:version':
      '下载并安装指定版本的 Xray；使用 latest 安装最新版。',
    'POST /panel/api/server/updatePanel':
      '发起面板更新并返回 runId。可用 version 指定稳定版本。Docker 仅在镜像变化时重建容器，不支持 dev=true。',
    'POST /panel/api/server/setUpdateChannel':
      '在 stable 和按提交滚动发布的 dev 更新通道之间切换；仅 dev 构建有效。',
    'POST /panel/api/server/updateGeofile': '更新默认 GeoIP 和 GeoSite 数据文件。',
    'POST /panel/api/server/updateGeofile/:fileName':
      '按文件名更新单个 Geo 数据文件，例如 geoip.dat 或 geosite.dat。',
    'POST /panel/api/server/logs/:count':
      '返回面板日志末尾指定数量的行；可筛选日志级别或读取系统日志。',
    'POST /panel/api/server/xraylogs/:count':
      '返回 Xray 进程日志末尾指定数量的行，并支持关键字和流量类型筛选。',
    'POST /panel/api/server/amneziawglogs/:count':
      '返回 AmneziaWG peer 实时活动信息及面板记录的 AmneziaWG 事件日志。',
    'POST /panel/api/server/importDB':
      '从上传的备份恢复面板数据库；支持的格式取决于当前数据库引擎，恢复后面板会重启。',
    'POST /panel/api/server/getNewEchCert': '为指定 SNI 生成新的 ECH 密钥对和配置列表。',
    'POST /panel/api/server/getCertHash':
      '计算证书 DER 的 SHA-256 十六进制哈希，供 pinnedPeerCertSha256 使用；可提供文件路径或 PEM/DER 内容。',
    'POST /panel/api/server/getRemoteCertHash':
      '对远程服务器执行 xray tls ping，并返回实时叶证书的 SHA-256 哈希。',
    'POST /panel/api/server/scanRealityTarget':
      '对候选 REALITY 目标执行 TLS 1.3 探测，返回可行性结果和证书 SAN DNS 名称。',
    'POST /panel/api/server/scanRealityTargets':
      '探测或发现 REALITY 目标，并按可行性和延迟排序返回各目标结果。',
    'GET /panel/api/server/clientIps':
      '获取完整的 inbound_client_ips 数据表，供节点同步近期活跃 IP。',
    'POST /panel/api/server/clientIps':
      '提交近期活跃 IP 时间戳，并与数据库现有记录合并以维护全局 IP 限制视图。',

    'GET /panel/api/clients/list': '列出所有客户端、所属入站 ID 和流量记录。',
    'GET /panel/api/clients/attachCandidates':
      '为入站附加选择器分页列出客户端候选项，并支持筛选或冻结符合条件的 ID 集合。',
    'GET /panel/api/clients/userSuggestions':
      '返回最多 50 个客户端邮箱，供路由规则用户选择器使用。',
    'GET /panel/api/clients/list/paged':
      '在服务端筛选、排序并分页列出精简客户端记录；汇总统计基于完整数据库记录集。',
    'GET /panel/api/clients/get/:email': '按邮箱获取客户端，包括其关联入站 ID 和外部配置 ID。',
    'GET /panel/api/clients/get':
      '通过 email 查询参数获取客户端；支持查询参数别名，以处理保留名称。',
    'GET /panel/api/clients/get/subId/:subId':
      '按订阅 ID 获取客户端；可返回多个客户端，并包含禁用、过期或未关联的记录。',
    'GET /panel/api/clients/get/tgId/:tgId':
      '按 Telegram 用户 ID 获取客户端；同一 ID 可对应多个客户端。',
    'POST /panel/api/clients/add':
      '创建客户端并一次性关联一个或多个入站；未提供的协议凭据由服务器生成。',
    'POST /panel/api/clients/renewalPreview':
      '预览客户端自动续期日期，不保存数据，也不重置任何计数。',
    'POST /panel/api/clients/update/:email':
      '按邮箱更新客户端，并将变更同步到所有关联入站；省略字段保持原值。',
    'POST /panel/api/clients/update':
      '通过 email 查询参数更新客户端；行为与路径形式的 update 接口相同。',
    'POST /panel/api/clients/del/:email':
      '按邮箱删除客户端及其所有入站关联；除非设置 keepTraffic=1，否则删除其流量记录。',
    'POST /panel/api/clients/del': '通过 email 查询参数删除客户端；行为与路径形式的 del 接口相同。',
    'DELETE /panel/api/clients/del': '根据节点推送先前识别的接收端记录执行客户端删除。',
    'POST /panel/api/clients/:email/attach':
      '将现有客户端关联到一个或多个其他入站；WireGuard 地址冲突时会报错。',
    'POST /panel/api/clients/:email/detach': '解除客户端与一个或多个入站的关联，但保留客户端记录。',
    'POST /panel/api/clients/:email/externalLinks':
      '完整替换客户端的外部分享链接和订阅列表；禁用或过期条目会保留但不输出到新订阅。',
    'GET /panel/api/clients/wireguardDevices': '列出客户端的 WireGuard 设备及其各入站地址。',
    'POST /panel/api/clients/wireguardDevices': '在客户端关联的所有 WireGuard 入站上创建一个设备。',
    'PUT /panel/api/clients/wireguardDevices/limit': '设置 WireGuard 设备数量上限。',
    'PATCH /panel/api/clients/wireguardDevices/:deviceId': '重命名或启用、禁用 WireGuard 设备。',
    'DELETE /panel/api/clients/wireguardDevices/:deviceId': '删除附加 WireGuard 设备并释放其地址。',
    'POST /panel/api/clients/resetAllTraffics':
      '重置所有客户端的上传和下载计数器；不影响配额和到期时间。',
    'POST /panel/api/clients/delDepleted': '删除流量配额耗尽或已过期的所有客户端。',
    'POST /panel/api/clients/delOrphans':
      '删除未关联任何入站的客户端及其流量、IP、HWID 和外部链接记录。',
    'GET /panel/api/clients/export': '导出所有客户端及其入站关联和流量数据，格式可直接重新导入。',
    'POST /panel/api/clients/import':
      '从 JSON 数据导入客户端；已有邮箱不会被覆盖，并会列入 skipped。',
    'POST /panel/api/clients/bulkAdjust':
      '批量调整客户端到期时间、流量配额或其他属性；也可批量追加外部链接和订阅。',
    'POST /panel/api/clients/bulkEnable': '批量启用客户端，并按入站更新运行中的 Xray 或远程节点。',
    'POST /panel/api/clients/bulkDisable':
      '批量禁用客户端，并按入站从运行中的 Xray 或远程节点移除用户。',
    'POST /panel/api/clients/bulkDel':
      '按邮箱或服务端解析的分组批量删除客户端；可选择保留流量统计。',
    'POST /panel/api/clients/bulkCreate':
      '批量创建客户端；可使用 subIdPrefix 生成带独立随机后缀的订阅 ID。',
    'POST /panel/api/clients/groups/bulkAdd':
      '将客户端加入分组，并在同一事务中更新其所属入站配置。',
    'POST /panel/api/clients/groups/bulkRemove':
      '清除客户端的分组归属并保留客户端；可按邮箱或指定分组范围选择。',
    'POST /panel/api/clients/bulkAttach':
      '批量将现有客户端关联到多个入站；大范围选择会启动后台任务。',
    'GET /panel/api/clients/bulkAttach/:id':
      '查询批量关联后台任务状态及各目标入站的关联、跳过和错误计数。',
    'GET /panel/api/clients/detachCandidates':
      '分页读取当前关联某入站的客户端，并可按冻结范围标记候选项。',
    'POST /panel/api/clients/detachCandidates/freeze':
      '冻结一个入站当前最多 100,000 个客户端关联并返回数量和不透明令牌。',
    'POST /panel/api/clients/bulkDetach':
      '批量解除客户端关联并保留记录和流量；支持指定客户端或冻结范围的后台任务。',
    'GET /panel/api/clients/bulkDetach/:id': '查询批量解除关联任务状态、处理计数和节点协调状态。',
    'POST /panel/api/clients/bulkResetTraffic':
      '批量清零客户端上传和下载计数器，并重新启用仅因配额耗尽而禁用的客户端。',
    'GET /panel/api/clients/groups': '列出所有客户端分组、成员数量及绑定的主机分组。',
    'POST /panel/api/clients/groups/:name/hosts':
      '替换客户端分组绑定的主机分组；空数组会清除绑定。',
    'GET /panel/api/clients/groups/clientPage':
      '分页读取分组候选项、成员或订阅 ID；支持搜索和冻结选择范围。',
    'GET /panel/api/clients/groups/subLinks/export': '以制表符分隔文本流导出分组的所有订阅链接。',
    'GET /panel/api/clients/groups/:name/emails': '返回指定分组当前成员的邮箱列表。',
    'POST /panel/api/clients/groups/create': '创建新分组，可选绑定主机规则。',
    'POST /panel/api/clients/groups/rename': '重命名分组，并可在同一事务中替换其主机规则。',
    'POST /panel/api/clients/groups/delete': '删除分组并清除客户端上的分组标签；不会删除客户端。',
    'POST /panel/api/clients/groups/resetTraffic':
      '重置分组页面显示的分组流量基线，不修改客户端计数器或配额。',
    'POST /panel/api/clients/resetTraffic/:email':
      '清零单个客户端的上传和下载计数器，并重新启用仅因配额耗尽而禁用的客户端。',
    'POST /panel/api/clients/updateTraffic/:email':
      '手动调整客户端上传和下载计数器，适用于从外部计费系统迁移。',
    'POST /panel/api/clients/ips/:email': '列出使用该客户端凭据连接过的来源 IP 及时间戳。',
    'POST /panel/api/clients/clearIps/:email': '清除客户端记录的 IP 列表。',
    'POST /panel/api/clients/hwids/:email':
      '列出客户端已注册的 HWID 设备、短指纹及封禁状态；不公开完整哈希。',
    'DELETE /panel/api/clients/hwids/:email':
      '清除客户端未封禁的 HWID 注册，使设备可重新注册；保留封禁设备及其封禁记录。',
    'DELETE /panel/api/clients/hwids/:email/:id': '移除一个未封禁的 HWID 设备并释放设备名额。',
    'POST /panel/api/clients/hwids/:email/:id/block': '封禁或解除封禁客户端订阅中的指定设备。',
    'POST /panel/api/clients/onlines': '列出心跳时间窗口内当前连接的客户端邮箱，并跨节点去重。',
    'POST /panel/api/clients/onlinesByGuid':
      '按实际托管客户端的节点 panelGuid 分组返回在线客户端邮箱。',
    'POST /panel/api/clients/clientIpsByGuid':
      '按观测到来源 IP 的节点 panelGuid 返回客户端 IP，供中心面板执行 IP 限制。',
    'POST /panel/api/clients/activeInbounds':
      '按托管节点 panelGuid 返回心跳时间窗口内有流量的入站 tag。',
    'POST /panel/api/clients/lastOnline': '返回客户端邮箱到最近在线 Unix 时间戳的映射。',
    'GET /panel/api/clients/traffic/:email': '获取指定客户端邮箱的流量计数器。',
    'GET /panel/api/clients/usageHistory/:email':
      '获取客户端用量窗口、各节点流量和元数据变更历史。',
    'GET /panel/api/clients/subLinks/:subId':
      '以 JSON 数组返回匹配订阅 ID 客户端的所有协议链接，不进行 Base64 编码。',
    'POST /panel/api/clients/happLink/:id':
      '在启用 Happ 链接生成时，根据当前订阅 URL 在本地生成新的 Happ crypt5 链接。',
    'GET /panel/api/clients/links/:email':
      '返回客户端所有关联入站的全部 URL；每个可公布端点生成一个链接。',

    'GET /panel/api/nodes/list': '列出所有已配置节点及其连接信息、健康状态和最近心跳数据。',
    'GET /panel/api/nodes/overview': '读取本地面板、全局去重客户端数量及采样的远程主机指标。',
    'POST /panel/api/nodes/mtls/ca':
      '获取本面板的节点认证 CA 公共 PEM 证书；首次调用时会按需生成 CA 和主面板客户端证书。',
    'POST /panel/api/nodes/mtls/trustCA': '设置本面板作为节点时信任的入站节点 API 客户端证书 CA。',
    'POST /panel/api/nodes/mtls/reloadClient':
      '验证已存储的主面板 mTLS 客户端凭据并使缓存连接失效，以便轮换证书。',
    'GET /panel/api/nodes/get/:id': '按 ID 获取单个节点。',
    'GET /panel/api/nodes/webCert/:id': '从节点获取其 Web TLS 证书和密钥文件路径。',
    'POST /panel/api/nodes/add':
      '注册远程节点；提交 URL、仅写入的 apiToken 和可选备注或 allowPrivateAddress。',
    'POST /panel/api/nodes/update/:id': '替换节点连接信息；省略或留空 apiToken 可保留现有令牌。',
    'POST /panel/api/nodes/del/:id': '删除节点；不会自动迁移绑定到该节点的入站。',
    'POST /panel/api/nodes/setEnable/:id': '暂停或恢复与此节点的流量同步。',
    'POST /panel/api/nodes/test':
      '使用未保存的连接信息探测节点，并返回与已注册节点相同的心跳快照。',
    'POST /panel/api/nodes/certFingerprint':
      '连接节点并返回其叶证书 SHA-256 Base64 指纹，供自签名证书固定使用。',
    'POST /panel/api/nodes/inbounds': '使用未保存的节点连接信息列出可供选择性导入的远程入站。',
    'POST /panel/api/nodes/probe/:id': '探测已有节点并更新缓存的健康状态。',
    'POST /panel/api/nodes/restartXray/:id':
      '重启指定的已启用节点上的 Xray；会中断现有 Xray 连接。',
    'POST /panel/api/nodes/restartPanel/:id':
      '请求重启指定节点上的面板和订阅服务；成功表示已安排重启。',
    'POST /panel/api/nodes/updatePanel':
      '触发所选节点上的官方面板自更新，并返回逐节点结果；离线或禁用节点会跳过。',
    'GET /panel/api/nodes/history/:id/:metric/:bucket':
      '获取指定节点的聚合指标历史，格式与 /server/history 相同。',

    'GET /panel/api/hosts/list': '列出所有主机，并按入站分组、按排序顺序排列。',
    'GET /panel/api/hosts/raw': '列出包含数字 ID 的所有主机记录，供按 ID 选择主机。',
    'GET /panel/api/hosts/get/:groupId': '按 Group ID 获取单个主机组。',
    'GET /panel/api/hosts/byInbound/:inboundId': '获取指定入站的主机，并按主机组分组。',
    'GET /panel/api/hosts/tags': '返回所有主机使用的去重排序 tag 集合。',
    'POST /panel/api/hosts/add': '在入站上创建主机组。',
    'POST /panel/api/hosts/update/:groupId': '替换主机组内容。',
    'POST /panel/api/hosts/del/:groupId': '删除主机组。',
    'POST /panel/api/hosts/setEnable/:groupId': '启用或禁用主机组。',
    'POST /panel/api/hosts/reorder':
      '按数组中 groupId 的位置设置主机组顺序；未指定的组保留原有相对顺序。',
    'POST /panel/api/hosts/bulk/add': '批量为入站添加主机组，功能与 /add 相同。',
    'POST /panel/api/hosts/bulk/setEnable': '一次启用或禁用多个主机组。',
    'POST /panel/api/hosts/bulk/del': '一次删除多个主机组。',

    'GET /panel/api/realityWatch/list':
      '列出所有受监控入站的状态，包括当前目标、备用目标、最近检查和切换历史。',
    'GET /panel/api/realityWatch/status/:id': '获取单个 REALITY 入站的监控状态。',
    'POST /panel/api/realityWatch/save/:id':
      '设置备用目标及故障目标是否自动替换；备用目标按优先级排列，最多 10 个。',
    'POST /panel/api/realityWatch/switch/:id':
      '立即将入站切换到指定目标，并返回新状态；目标必须通过服务端检查和真实 REALITY 连接测试。',
    'POST /panel/api/realityWatch/test':
      '从此服务器检查目标并尝试真实 REALITY 连接；任一检查失败都会返回不可行原因。',

    'POST /panel/api/backuptotgbot':
      '将最新数据库备份发送到所有配置为管理员收件人的 Telegram 聊天。',

    'POST /panel/api/mcp':
      '无状态、可流式传输的 HTTP MCP 端点，提供面板工具并使用调用者凭据执行对应 API 路由；默认关闭。',

    'POST /panel/api/setting/all':
      '返回所有面板设置，包括 Web 服务器、Telegram bot、订阅、安全和 LDAP 配置。',
    'POST /panel/api/setting/defaultSettings':
      '根据请求主机返回计算出的默认设置，供预览全新安装配置使用。',
    'POST /panel/api/setting/factoryDefaults':
      '返回浏览器安全设置项的出厂默认值；不包含安装专属数据或凭据。',
    'POST /panel/api/setting/update':
      '一次性保存所有面板设置；请求结构与 /all 返回值相同，写入前会验证设置。',
    'POST /panel/api/setting/validateRegex': '使用后端 Go RE2 编译器验证正则表达式，不会保存。',
    'POST /panel/api/setting/updateUser':
      '修改面板管理员用户名和密码；需验证当前凭据，成功后会刷新会话。',
    'POST /panel/api/setting/restartPanel':
      '等待 3 秒后重启整个 Huzf 进程；连接会中断，面板通常在数秒后恢复。',
    'POST /panel/api/setting/testSmtp': '测试 SMTP 连接，并逐阶段报告连接、认证和发送结果。',
    'POST /panel/api/setting/testTgBot': '向已配置聊天发送测试消息，以测试 Telegram bot 连接。',
    'POST /panel/api/setting/tgBotCapabilities':
      '报告已配置 bot 的能力；若 Telegram inline mode 未启用，面板会提示。',
    'POST /panel/api/setting/testDiscord': '向已配置频道发送测试 embed，以测试 Discord bot 连接。',
    'POST /panel/api/setting/testWechat':
      '使用已保存的 WeChat 目标发送文本测试通知；需先启用 WeChat 通知。',
    'GET /panel/api/setting/getDefaultJsonConfig': '返回此版本面板内置的默认 Xray JSON 配置模板。',

    'GET /panel/api/setting/apiTokens': '列出所有 API 令牌及其元数据；不会返回令牌明文。',
    'POST /panel/api/setting/apiTokens/create':
      '创建指定 scope 的 API 令牌；生成的明文仅返回一次，服务器只保存哈希。',
    'POST /panel/api/setting/apiTokens/delete/:id':
      '永久删除令牌；使用该令牌的调用方将立即无法通过认证。',
    'POST /panel/api/setting/apiTokens/setEnabled/:id':
      '启用或禁用令牌，不删除令牌；禁用的令牌在下次请求时会被拒绝。',

    'POST /panel/api/xray/':
      '返回 Xray 配置模板、可用入站 tag、客户端 reverse tag 和 outbound 测试 URL。',
    'GET /panel/api/xray/getDefaultJsonConfig':
      '返回面板内置的默认 Xray 配置，与 /panel/api/setting/getDefaultJsonConfig 相同。',
    'GET /panel/api/xray/getOutboundsTraffic':
      '返回所有 outbound 的流量统计，包括上传、下载和总量。',
    'GET /panel/api/xray/getXrayResult':
      '返回最近的 Xray 进程标准输出和错误输出，供检查启动错误或运行时警告。',
    'POST /panel/api/xray/update': '保存 Xray JSON 配置模板，并可选保存 outbound 测试 URL。',
    'POST /panel/api/xray/warp/:action':
      '管理 Cloudflare Warp 集成；action 指定查询、注册、删除、换 IP、设置许可证或轮换间隔等操作。',
    'POST /panel/api/xray/nord/:action':
      '管理 NordVPN 集成；action 指定查询国家或服务器、注册、设置 API key、读取或删除数据等操作。',
    'POST /panel/api/xray/pia/:action':
      '管理 PIA WireGuard 集成；action 指定查询服务器、登录、读取或删除凭据、注册 WireGuard key 等操作。',
    'POST /panel/api/xray/resetOutboundsTraffic': '按 tag 重置指定 outbound 的流量计数器。',
    'POST /panel/api/xray/testOutbound':
      '测试单个 outbound 配置；可选提供全部 outbounds 以解析 sockopt.dialerProxy 依赖。',
    'POST /panel/api/xray/testOutbounds':
      '通过同一个临时 Xray 实例批量测试最多 50 个 outbound，并按输入顺序返回延迟和连接耗时信息。',
    'POST /panel/api/xray/balancerStatus':
      '查询运行中 core 的路由负载均衡器状态，包括当前覆盖目标和策略优选目标。',
    'POST /panel/api/xray/balancerOverride':
      '实时指定负载均衡器始终选择某个 outbound；重启 Xray 或目标被删除时覆盖会清除。',
    'POST /panel/api/xray/routeTest':
      '模拟连接并查询运行中 core 的路由器会选择哪个 outbound；不会发送实际流量。',
    'GET /panel/api/xray/geodata/files':
      '列出 Xray 资源目录中的 Geo 数据库文件及其格式、大小、修改时间和类别数量。',
    'GET /panel/api/xray/geodata/categories': '分页列出 Geo 数据库类别、条目数量及域名属性。',
    'GET /panel/api/xray/geodata/entries':
      '分页读取指定类别中的规则；geosite 数据库返回域名规则，geoip 数据库返回 CIDR。',
    'POST /panel/api/xray/geodata/validate':
      '检查路由 token 是否能在磁盘数据库中解析，并仅返回无法解析的项及原因。',
    'GET /panel/api/xray/outbound-subs': '按创建时间从新到旧列出所有 outbound 订阅。',
    'POST /panel/api/xray/outbound-subs':
      '创建 outbound 订阅；抓取并解析 URL，生成稳定 tag 后合并到运行中的 Xray 配置。',
    'POST /panel/api/xray/outbound-subs/:id':
      '按 ID 更新 outbound 订阅，接受与创建接口相同的表单字段。',
    'DELETE /panel/api/xray/outbound-subs/:id': '按 ID 删除 outbound 订阅。',
    'POST /panel/api/xray/outbound-subs/:id/del':
      '按 ID 删除 outbound 订阅，供不支持 DELETE 的客户端使用。',
    'POST /panel/api/xray/outbound-subs/:id/refresh':
      '立即重新抓取并解析订阅，返回 outbounds 并通知 Xray 重新加载。',
    'POST /panel/api/xray/outbound-subs/:id/move': '将订阅的优先级上移或下移一位，调整其合并顺序。',
    'POST /panel/api/xray/outbound-subs/parse': '预览订阅 URL；抓取并解析 outbounds，但不保存。',

    'GET /panel/api/sub-balancers': '按排序顺序列出所有订阅负载均衡器及其问题提示。',
    'POST /panel/api/sub-balancers':
      '创建订阅负载均衡器；至少位于一个所选入站的客户端会在 JSON 订阅中看到它。',
    'POST /panel/api/sub-balancers/:id': '按 ID 更新负载均衡器，接受与创建接口相同的表单字段。',
    'DELETE /panel/api/sub-balancers/:id': '按 ID 删除负载均衡器。',
    'POST /panel/api/sub-balancers/:id/del': '按 ID 删除负载均衡器，供不支持 DELETE 的客户端使用。',

    'GET /{subPath}:subid':
      '返回订阅 ID 对应的所有已启用客户端链接并进行 Base64 编码；也支持信息页或 JSON 状态视图。',
    'HEAD /{subPath}:subid': '返回与 GET 相同的状态和订阅元数据响应头，不返回响应正文。',
    'GET /{subPath}:subid/hwid-status':
      '返回订阅的 HWID 设备名额统计；只读，不会注册设备或占用名额。',
    'HEAD /{subPath}:subid/hwid-status': '返回 HWID 设备名额状态码和响应头，不返回响应正文。',
    'GET /{jsonPath}:subid': '以代理配置 JSON 数组形式返回订阅；仅在设置中启用 JSON 订阅时可用。',
    'HEAD /{jsonPath}:subid':
      '返回 JSON 订阅状态和元数据响应头，不返回正文；仅在启用 JSON 订阅时注册。',
    'GET /{clashPath}:subid':
      '以 Clash/Mihomo 兼容 YAML 配置形式返回订阅；仅在设置中启用 Clash 订阅时可用。',
    'HEAD /{clashPath}:subid':
      '返回 Clash 订阅状态和元数据响应头，不返回正文；仅在启用 Clash 订阅时注册。',

    'GET /ws':
      '将 HTTP 连接升级为 WebSocket；需要已认证的会话 Cookie，不支持 Bearer token 认证。连接成功后服务器会推送 JSON 消息。',
  },
};

export const zhCNWebSocketDocs = {
  tabTitle: 'WebSocket 实时事件',
  eventSummaries: {
    status: '每两秒推送一次服务器健康状态快照；负载与 server/status 的 obj 相同。',
    traffic:
      '推送实时流量增量、在线状态、节点及最近在线时间映射；TUIC 还会发送带来源标记和采样间隔的客户端流量增量。',
    client_stats:
      '推送客户端绝对计数器和/或入站汇总；snapshot 表示 clients 是完整快照还是仅包含近期活跃记录。',
    inbounds: '入站发生变更后推送完整入站列表；规模较大时可改用 invalidate。',
    outbounds: '周期性流量采集后推送当前 outbound 流量记录。',
    nodes: '心跳探测周期后推送当前节点树。',
    notification: '推送由服务器操作产生的面板内通知。',
    xray_state: 'Xray 停止、重启或出错后推送进程状态变化。',
    invalidate: '请求客户端重新通过 REST 获取数据；clients 是 invalidate 负载类型，不是顶层事件。',
  },
} as const;
