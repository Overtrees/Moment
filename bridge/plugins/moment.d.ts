// Moment 扩展脚本类型声明（作者工具链，
// 三期契约 bridge/contract/PHASE3.md §7）。
// 类型在位不冒充运行时注入：触发面已启用
// （features.triggers 认调度模块在位，形态
// 明细 capabilities.triggers，授权默认关逐
// 插件勾选），moment.invocation 已注入；
// 命令位已启用 slash 一面（features.commands
// 认声明∩逐插件授权，授权默认关，形态明细
// capabilities.commands）；AI 已启用
// （features.ai 认声明∩独立授权，授权默认
// 关逐 mode 勾选，形态明细
// capabilities.ai）；插件须先探
// moment.capabilities().features 再用。

interface MomentCapabilities {
  apiVersion: string;
  hostVersion: string;
  platform: "ios" | "web";
  tools: string[];
  declaredTools: string[];
  layers: { read: string[]; write: string[];
    ops: string[] };
  grants: { read: boolean; write: boolean;
    ops: boolean; ui: boolean;
    net?: boolean; ai?: boolean;
    commands?: boolean };
  features: {
    call: boolean; confirm: boolean;
    log: boolean; uiDrive: boolean;
    data: boolean; events: boolean;
    queue: boolean; queueDrain: boolean;
    net: boolean; share: boolean;
    config: boolean; ai: boolean;
    commands: boolean; triggers: boolean;
    attachments?: boolean;
  };
  commands?: {
    placements: string[];
    declared: string[]; granted: boolean;
  };
  triggers?: {
    form: string; schedule: boolean;
    event: boolean; shortcut: boolean;
    declared: string[]; granted: boolean;
    ledgerPersistent: boolean;
    policies: string[]; deferExpireMs: number;
  };
  limits: Record<string, number>;
  timeoutSeconds: number;
  maxCalls: number;
}

/** 运行上下文（三期，启用段注入；冻结只读）。 */
interface MomentInvocation {
  kind: "manual" | "command" | "trigger"
    | "shortcut";
  runId: string;
  commandId?: string;
  placement?: "slash" | "toolbar" | "noteMenu"
    | "home";
  triggerId?: string;
  noteId?: string;
  blockId?: string;
  /** 仅用户手势且篇未锁定时给，≤8192B。 */
  selectionText?: string;
  selectionTruncated?: boolean;
  event?: { topic: "notes.changed";
    memoId: string; changeKind: string };
}

interface MomentAiGenerateArgs {
  prompt: string;
  system?: string;
  maxOutputTokens?: number;
  temperature?: number;
  /** 附件句柄（purpose=ai，见附件句柄契约）。 */
  attachments?: string[];
}

interface MomentAiGenerateResult {
  text: string;
  mode: "on-device" | "byok" | "mcp";
  model: string;
  usage?: { inputTokens: number;
    outputTokens: number };
  finishReason: string;
}

interface MomentPluginApi {
  /** 同步语义；失败抛 Error 带 error.code。 */
  call(tool: string, args?: unknown): unknown;
  log(message: string): void;
  confirm(title: string, message: string): boolean;
  capabilities(): MomentCapabilities;
  /** 界面操控（独立第四层授权）。 */
  ui: {
    tap(x: number, y: number): unknown;
    scroll(dx: number, dy: number): unknown;
    input(text: string): unknown;
    /** 组字模拟半拟真（宿主 API 1.1）：步序
     * {marked}|{commit}|{unmark:true}|
     * {probe:true}，逐拍回 sel/marked/lag/
     * caretRect。旧宿主无此函数，插件须先
     * 探 typeof 降级、不假跑。不等价真 IME。 */
    compose(steps: Array<
      { marked: string } | { commit: string }
      | { unmark: true } | { probe: true }>):
      { action: "compose"; semiReal: true;
        beats: Array<Record<string, number
          | string>>;
        maxLag: number; foldRows: number;
        commitEnd: number };
  };
  /** 插件隔离区（双端同语义同配额）。 */
  data: {
    get(key: string): unknown;
    set(key: string, value: unknown): void;
    delete(key: string): void;
    keys(): string[];
  };
  /** 系统分享面（二期，features.share 默认关）。 */
  share?(payload: { title?: string;
    text?: string; url?: string }):
    { presented: boolean; completed: boolean;
      target: string | null };
  /** AI 生成面（三期启用段，features.ai
   * 认声明∩独立授权、默认关；端侧无可用
   * 回 ai_provider_unavailable 不冒充）。 */
  ai?: {
    generate(args: MomentAiGenerateArgs):
      MomentAiGenerateResult;
  };
  /** 运行上下文（三期，启用段注入）。 */
  invocation?: MomentInvocation;
  /** 受控网络面（features.net 认 net 声明
   * ∩第五维授权默认关∩逐次确认；契约
   * bridge/contract/NET.md §3）。headers
   * 只许 Accept/Content-Type/
   * Accept-Language，凭据经 credentialSlot
   * 宿主注入脚本不见明文；4xx/5xx 不抛错
   * 回 status，契约/传输错误抛 Error 带
   * error.code。 */
  net?: {
    request(args: {
      host: string;
      method: string;
      path: string;
      query?: Record<string, string>;
      headers?: Record<string, string>;
      body?: string;
      credentialSlot?: string;
    }): {
      status: number;
      headers: { "content-type": string };
      bodyText: string;
    };
  };
  /** 配置只读面（features.config 认 config
   * 声明）：非密回有效值，secret 恒 null，
   * 未声明/未填回 undefined；无写面，
   * 配置写入只经扩展页 UI（桥面
   * plugins_manage config_set 非密除外）。 */
  config?: {
    get(key: string): unknown;
    has(key: string): boolean;
  };
  /** 附件句柄面（契约
   * bridge/contract/ATTACHMENT-HANDLES.md；
   * features.attachments 认声明∩授权。
   * 双端已注入（iOS 2026-12-28 线 K 落
   * 地），插件须先探 features 再用，不假
   * 跑）。句柄短时
   * 有效，purpose 限 net|share|ai|read，
   * 锁定篇不可读。 */
  attachments?: {
    open(args: {
      noteId: string;
      attachmentId: string;
      purpose: "net" | "share" | "ai" | "read";
    }): {
      handle: string; name: string;
      mime: string; bytes: number;
      expiresAt: number;
    };
    stat(handle: string): {
      name: string; mime: string;
      bytes: number; expiresAt: number;
    };
    readChunk(handle: string, args: {
      offset: number; maxBytes: number;
    }): {
      dataB64: string; offset: number;
      returnedBytes: number;
      nextOffset?: number;
    };
    close(handle: string): { closed: boolean };
    beginWrite(args: {
      noteId: string; name: string;
      mime: string; totalBytes: number;
    }): { uploadId: string; expiresAt: number };
    writeChunk(uploadId: string, args: {
      seq: number; dataB64: string;
    }): { receivedBytes: number };
    commitWrite(uploadId: string): {
      attachmentId: string; blockId: string;
    };
    abortWrite(uploadId: string):
      { aborted: boolean };
  };
}

declare const moment: MomentPluginApi;
