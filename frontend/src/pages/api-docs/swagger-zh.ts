const SWAGGER_ZH_TEXT: Record<string, string> = {
  Accept: '接受',
  Accepted: '已授权',
  Authorize: '授权',
  'API requires the following scopes. Select which ones you want to grant to Swagger UI.':
    'API 需要以下权限范围。请选择要授予 Swagger UI 的权限。',
  'Apply credentials': '应用凭据',
  'Available authorizations': '可用授权',
  'Basic authorization': '基本身份验证',
  Authorized: '已授权',
  'Available values': '可用值',
  'Remove authorization': '移除授权',
  'Scopes are used to grant an application different levels of access to data on behalf of the end user.':
    '权限范围用于授予应用代表最终用户访问数据的不同级别。',
  'Select which ones you want to grant to Swagger UI.': '请选择要授予 Swagger UI 的权限。',
  'Modified value': '已修改的值',
  Cancel: '取消',
  Clear: '清除',
  Close: '关闭',
  Code: '状态码',
  Controls: '控制项',
  Curl: 'Curl',
  Description: '描述',
  Details: '详情',
  Execute: '执行',
  Example: '示例',
  'Example Description': '示例说明',
  'Example Value': '示例值',
  Examples: '示例',
  Extensions: '扩展',
  Field: '字段',
  Flow: '流程',
  Headers: '请求头',
  In: '位置',
  Links: '链接',
  Logout: '退出登录',
  'Media type': '媒体类型',
  Name: '名称',
  'No links': '无链接',
  'No parameters': '无参数',
  Parameters: '参数',
  Password: '密码',
  'Parameter content type': '参数内容类型',
  'Request body': '请求体',
  'Request URL': '请求地址',
  'Request headers': '请求头',
  Reset: '重置',
  Response: '响应',
  'Response body': '响应体',
  'Response content type': '响应内容类型',
  'Response headers': '响应头',
  Responses: '响应',
  'Request duration': '请求耗时',
  'Server response': '服务器响应',
  Schemas: '模型',
  Scopes: '权限范围',
  'Select a definition': '选择定义',
  'Send empty value': '发送空值',
  Servers: '服务器',
  'Try it out': '试一下',
  Type: '类型',
  Value: '值',
  Username: '用户名',
  'Unable to render this definition': '无法渲染此定义',
  Undocumented: '未记录',
  'Default value': '默认值',
  'Filter by tag': '按标签筛选',
  'Find more details': '查看更多详情',
  'Failed to load API definition.': '加载 API 定义失败。',
  'No API definition provided.': '未提供 API 定义。',
  'No operations defined in spec!': '规范中未定义任何操作！',
  'OpenID Connect URL': 'OpenID Connect 地址',
  'Authorization URL': '授权地址',
  'Token URL': '令牌地址',
  'Client credentials location': '客户端凭据位置',
  'Authorization header': '授权请求头',
  'Warning: Deprecated': '警告：已弃用',
};

export function translateSwaggerText(value: string): string {
  const trimmed = value.trim();
  return SWAGGER_ZH_TEXT[trimmed] ?? value;
}

export function localizeSwaggerUiToChinese(root: HTMLElement): MutationObserver {
  const translate = () => {
    const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
    let node: Node | null;
    while ((node = walker.nextNode())) {
      const parent = node.parentElement;
      if (parent?.closest('code,pre,script,style,textarea')) continue;
      if (node.nodeValue) {
        const translated = translateSwaggerText(node.nodeValue);
        if (translated !== node.nodeValue) node.nodeValue = translated;
      }
    }

    for (const attribute of ['placeholder', 'aria-label', 'title']) {
      root.querySelectorAll<HTMLElement>(`[${attribute}]`).forEach((element) => {
        const value = element.getAttribute(attribute);
        if (value) element.setAttribute(attribute, translateSwaggerText(value));
      });
    }
  };

  translate();
  const observer = new MutationObserver(translate);
  observer.observe(root, { characterData: true, childList: true, subtree: true });
  return observer;
}
