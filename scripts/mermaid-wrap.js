/**
 * 站点过滤器：渲染前把 ```mermaid 围栏转换为 Butterfly 的 {% mermaid %} 标签。
 * 保持 markdown 源文件可移植（标准语法），渲染交给主题原生通道。
 * priority=1：必须先于 Hexo 内置 backtickCodeBlock（默认 10）执行，
 * 否则围栏先被转成 {% code %} 标签，此处将匹配不到。
 *
 * 深色底版（与信息卡片 #0d1b2e 统一）：theme 固定 base+darkMode，
 * 不随站点明暗模式切换；节点配色语义见 source/css/custom.css 注释。
 */
const MERMAID_CONFIG = JSON.stringify({
  theme: 'base',
  themeVariables: {
    darkMode: true,
    background: '#0d1b2e',
    primaryColor: '#16273f',
    primaryTextColor: '#e8eef7',
    primaryBorderColor: '#7ab8f5',
    lineColor: '#6aa9ec',
    edgeLabelBackground: '#1c2f4a'
  }
})

hexo.extend.filter.register('before_post_render', function (data) {
  if (data.content && data.content.includes('```mermaid')) {
    console.log('[mermaid-wrap] converting fences in', data.source);
    data.content = data.content.replace(/```mermaid\r?\n([\s\S]*?)```/g, function (m, code) {
      return "{% mermaid '" + MERMAID_CONFIG + "' %}\n" + code + '{% endmermaid %}';
    });
  }
  return data;
}, 1);
