// Moment 扩展脚本类型声明（作者工具链，
// 三期契约 bridge/contract/PHASE3.md §7）。
// 类型在位不冒充运行时注入：命令位/触发/AI
// 面开关默认关，features.commands/triggers/
// ai 恒 false 时宿主不渲染、不调度、不注入
// moment.ai 与 moment.invocation；插件须先探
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
    ops: boolean; ui: boolean };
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
  /** AI 生成面（三期，features.ai 默认关）。 */
  ai?: {
    generate(args: MomentAiGenerateArgs):
      MomentAiGenerateResult;
  };
  /** 运行上下文（三期，启用段注入）。 */
  invocation?: MomentInvocation;
}

declare const moment: MomentPluginApi;
