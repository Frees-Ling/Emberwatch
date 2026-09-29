/* 余烬守夜人 · 文档站交互层
 *
 * 安全约定：所有用户数据一律经 textContent / value / dataset 写入，绝不拼进 innerHTML。
 * 模板字符串里出现的 HTML 全是静态结构，不含任何外部输入。
 * 变更类请求统一带上 X-Emberwatch 头，服务端据此拒绝跨站写入。
 */
(function () {
  "use strict";

  var CSRF = { "X-Emberwatch": "1", "Content-Type": "application/json" };

  /* ---------------------------------------------------------------- 工具 */

  function el(tag, className, text) {
    var node = document.createElement(tag);
    if (className) node.className = className;
    if (text !== undefined && text !== null) node.textContent = String(text);
    return node;
  }

  var toastTimer = null;
  function toast(message, isError) {
    var box = document.getElementById("toast");
    if (!box) return;
    box.textContent = message;
    box.className = "toast show" + (isError ? " toast-error" : "");
    box.hidden = false;
    if (toastTimer) clearTimeout(toastTimer);
    toastTimer = setTimeout(function () {
      box.className = "toast";
      box.hidden = true;
    }, 3600);
  }

  function api(method, path, body) {
    var options = { method: method, headers: CSRF };
    if (body !== undefined) options.body = JSON.stringify(body);
    return fetch(path, options).then(function (response) {
      return response.json().catch(function () { return {}; }).then(function (data) {
        if (!response.ok) throw new Error(data.error || ("请求失败（" + response.status + "）"));
        return data;
      });
    });
  }

  /* ------------------------------------------------------------ 弹窗框架 */

  var MODAL_TEMPLATE =
    '<div class="modal-backdrop" data-close></div>' +
    '<div class="modal" role="dialog" aria-modal="true">' +
    '  <div class="modal-head"><h2 data-modal-title></h2>' +
    '    <button class="icon-btn" data-close aria-label="关闭">✕</button></div>' +
    '  <div class="modal-body" data-modal-body></div>' +
    '  <div class="modal-foot">' +
    '    <span class="modal-hint" data-modal-hint></span>' +
    '    <button class="btn" data-close>取消</button>' +
    '    <button class="btn-primary" data-submit>提交</button>' +
    '  </div>' +
    '</div>';

  var currentModal = null;

  function openModal(config) {
    closeModal();
    var wrap = el("div", "modal-wrap");
    wrap.innerHTML = MODAL_TEMPLATE; // 纯静态结构，无外部输入
    document.body.appendChild(wrap);
    currentModal = wrap;

    wrap.querySelector("[data-modal-title]").textContent = config.title;
    wrap.querySelector("[data-modal-hint]").textContent = config.hint || "";
    if (config.submitLabel) {
      wrap.querySelector("[data-submit]").textContent = config.submitLabel;
    }

    var body = wrap.querySelector("[data-modal-body]");
    (config.fields || []).forEach(function (field) {
      body.appendChild(buildField(field));
    });
    if (config.optionsEditor) {
      body.appendChild(buildOptionsEditor(config.optionsEditor));
    }
    if (config.context) {
      var ctx = el("p", "modal-context");
      ctx.textContent = "位置：" + config.context;
      body.appendChild(ctx);
    }

    wrap.addEventListener("click", function (event) {
      if (event.target.hasAttribute("data-close")) closeModal();
    });
    wrap.querySelector("[data-submit]").addEventListener("click", function () {
      var payload = collect(wrap, config);
      if (payload === null) return;
      var method = config.method || "POST";
      var path = config.path || ("/api/" + config.collection);
      api(method, path, payload)
        .then(function () {
          closeModal();
          toast(method === "POST"
            ? ("已提交到收件箱：" + (payload.title || "已提交"))
            : "已记录你的决定");
          if (config.after) config.after();
          else if (method !== "POST") location.reload();
        })
        .catch(function (error) { toast(error.message, true); });
    });

    document.addEventListener("keydown", escClose);
    var first = body.querySelector("input, textarea");
    if (first) first.focus();
  }

  function escClose(event) {
    if (event.key === "Escape") closeModal();
  }

  function closeModal() {
    if (currentModal) {
      currentModal.remove();
      currentModal = null;
      document.removeEventListener("keydown", escClose);
    }
  }

  function buildField(field) {
    var wrap = el("label", "field");
    wrap.appendChild(el("span", "field-label", field.label + (field.required ? " *" : "")));
    var input;
    if (field.type === "textarea") {
      input = el("textarea");
      input.rows = field.rows || 5;
    } else if (field.type === "select") {
      input = el("select");
      field.choices.forEach(function (choice) {
        var option = el("option", null, choice.label);
        option.value = choice.value;
        input.appendChild(option);
      });
    } else {
      input = el("input");
      input.type = "text";
    }
    input.name = field.name;
    if (field.placeholder) input.placeholder = field.placeholder;
    if (field.value) input.value = field.value;
    if (field.required) input.required = true;
    wrap.appendChild(input);
    if (field.help) wrap.appendChild(el("span", "field-help", field.help));
    return wrap;
  }

  function buildOptionsEditor(config) {
    var wrap = el("div", "options-editor");
    wrap.appendChild(el("span", "field-label", "候选项（至少一个）"));
    var list = el("div", "opt-rows");
    wrap.appendChild(list);

    function addRow(preset) {
      var row = el("div", "opt-row");
      var label = el("input");
      label.type = "text";
      label.placeholder = "方案名称";
      label.className = "opt-label";
      if (preset && preset.label) label.value = preset.label;

      var detail = el("textarea");
      detail.rows = 3;
      detail.placeholder = "这个方案的理由、代价与影响";
      detail.className = "opt-detail";
      if (preset && preset.detail) detail.value = preset.detail;

      var recWrap = el("label", "opt-rec");
      var rec = el("input");
      rec.type = "checkbox";
      rec.className = "opt-recommended";
      if (preset && preset.recommended) rec.checked = true;
      recWrap.appendChild(rec);
      recWrap.appendChild(el("span", null, "推荐"));

      var remove = el("button", "link-btn danger", "移除");
      remove.type = "button";
      remove.addEventListener("click", function () { row.remove(); });

      row.appendChild(label);
      row.appendChild(detail);
      var foot = el("div", "opt-foot");
      foot.appendChild(recWrap);
      foot.appendChild(remove);
      row.appendChild(foot);
      list.appendChild(row);
    }

    (config.presets || [{}]).forEach(addRow);
    var add = el("button", "btn", "＋ 添加方案");
    add.type = "button";
    add.addEventListener("click", function () { addRow({}); });
    wrap.appendChild(add);
    return wrap;
  }

  function collect(wrap, config) {
    var payload = {};
    var missing = null;
    (config.fields || []).forEach(function (field) {
      var input = wrap.querySelector('[name="' + field.name + '"]');
      var value = input ? input.value.trim() : "";
      if (field.required && !value) {
        if (!missing) missing = field.label;
        return;
      }
      if (value) payload[field.name] = value;
    });
    if (missing) {
      toast("请填写：" + missing, true);
      return null;
    }
    if (config.optionsEditor) {
      var options = [];
      wrap.querySelectorAll(".opt-row").forEach(function (row) {
        var label = row.querySelector(".opt-label").value.trim();
        if (!label) return;
        options.push({
          label: label,
          detail: row.querySelector(".opt-detail").value.trim(),
          recommended: row.querySelector(".opt-recommended").checked
        });
      });
      if (!options.length) {
        toast("待决策至少要有一个候选项", true);
        return null;
      }
      payload.options = options;
    }
    if (config.extra) Object.assign(payload, config.extra());
    return payload;
  }

  /* ------------------------------------------------------- 四类提交入口 */

  function pagePath() {
    var article = document.getElementById("doc-body");
    return article ? article.dataset.path : "";
  }

  function ideaModal(section) {
    openModal({
      collection: "ideas",
      title: "添加新设想",
      hint: "提交后进入收件箱的「新设想」，由你决定采纳、调整或暂缓。",
      context: pagePath() || "工作台",
      fields: [
        { name: "title", label: "一句话设想", required: true, placeholder: "例如：后期怪潮用连锁清场换资源" },
        { name: "body", label: "详细说明", type: "textarea", required: true,
          placeholder: "玩家价值、预期规则、失败情况与验证方法" },
        { name: "tags", label: "标签", placeholder: "空格或逗号分隔，例如：玩法 后期 性能" }
      ],
      extra: function () {
        var data = { author: "我" };
        if (pagePath()) data.page = pagePath();
        if (section) data.section = section;
        return data;
      }
    });
  }

  function todoModal(section) {
    openModal({
      collection: "todos",
      title: "添加待办反馈",
      hint: "记下需要修改或补充的地方。",
      context: pagePath() || "工作台",
      fields: [
        { name: "body", label: "要做的事", type: "textarea", required: true,
          placeholder: "例如：补一节讲成就存档迁移" },
        { name: "priority", label: "优先级", type: "select", value: "normal",
          choices: [{ value: "low", label: "低" }, { value: "normal", label: "普通" },
                    { value: "high", label: "高" }] }
      ],
      extra: function () {
        var data = { author: "我" };
        if (pagePath()) data.page = pagePath();
        if (section) data.section = section;
        return data;
      }
    });
  }

  function decisionModal(section) {
    openModal({
      collection: "decisions",
      title: "提出待决策",
      hint: "给出若干方案与理由，选定后进入「已确认的项目决策」。",
      context: pagePath() || "工作台",
      fields: [
        { name: "question", label: "要决定什么", required: true, placeholder: "例如：并发蓄力上限是否从 4 提到 5" },
        { name: "context", label: "背景与影响", type: "textarea",
          placeholder: "为什么要决定、不决定的后果、依赖关系" }
      ],
      optionsEditor: { presets: [{}, {}] },
      extra: function () {
        var data = { author: "我" };
        if (pagePath()) data.page = pagePath();
        if (section) data.section = section;
        return data;
      }
    });
  }

  function commentModal(sectionId, sectionText, quote) {
    openModal({
      collection: "comments",
      title: "逐段评论",
      hint: "评论挂在具体段落上，刷新后仍在。",
      context: (pagePath() || "") + (sectionText ? " § " + sectionText : ""),
      fields: [
        { name: "body", label: "评论", type: "textarea", required: true,
          placeholder: "这一段的问题或想法" }
      ],
      extra: function () {
        return {
          author: "我",
          page: pagePath(),
          section: sectionText || sectionId || "",
          quote: quote || ""
        };
      }
    });
  }

  /* --------------------------------------------- 在文档页注入段落控件 */

  function decorateSections() {
    var article = document.getElementById("doc-body");
    if (!article) return;

    // 每个二级/三级标题旁挂一个评论按钮。
    article.querySelectorAll("h2, h3").forEach(function (heading) {
      var section = heading.closest("section");
      var sectionId = section ? section.id : (heading.id || "");
      var button = el("button", "sec-comment", "💬");
      button.type = "button";
      button.title = "为这一段添加评论";
      button.setAttribute("aria-label", "为这一段添加评论");
      button.addEventListener("click", function () {
        var selection = window.getSelection();
        var quote = selection && !selection.isCollapsed ? String(selection) : "";
        commentModal(sectionId, heading.textContent.trim(), quote);
      });
      heading.appendChild(button);
    });

    // 选中文字后就地评论。
    var floatBtn = el("button", "float-comment", "评论选中文字");
    floatBtn.type = "button";
    floatBtn.hidden = true;
    document.body.appendChild(floatBtn);

    document.addEventListener("mouseup", function () {
      var selection = window.getSelection();
      var text = selection ? String(selection).trim() : "";
      if (!text || text.length < 4) {
        floatBtn.hidden = true;
        return;
      }
      var anchor = selection.anchorNode;
      var host = anchor && (anchor.nodeType === 1 ? anchor : anchor.parentElement);
      if (!host || !article.contains(host)) {
        floatBtn.hidden = true;
        return;
      }
      var rect = selection.getRangeAt(0).getBoundingClientRect();
      floatBtn.style.top = (window.scrollY + rect.top - 40) + "px";
      floatBtn.style.left = (window.scrollX + rect.left) + "px";
      floatBtn.hidden = false;
      floatBtn.dataset.quote = text;
      var heading = host.closest("section");
      var headingNode = heading ? heading.querySelector("h2, h3") : null;
      floatBtn.dataset.section = headingNode ? headingNode.textContent.trim() : "";
    });

    floatBtn.addEventListener("click", function () {
      commentModal("", floatBtn.dataset.section || "", floatBtn.dataset.quote || "");
      floatBtn.hidden = true;
    });
  }

  /* ------------------------------------------------------- 收件箱操作 */

  function bindInbox() {
    document.addEventListener("click", function (event) {
      var target = event.target;

      var statusBtn = target.closest("[data-status]");
      if (statusBtn) {
        var card = statusBtn.closest(".record");
        if (!card) return;
        api("PATCH", "/api/" + card.dataset.collection + "/" + card.dataset.id,
            { status: statusBtn.dataset.status })
          .then(function () { toast("状态已更新"); location.reload(); })
          .catch(function (error) { toast(error.message, true); });
        return;
      }

      var chooseBtn = target.closest("[data-choose]");
      if (chooseBtn) {
        chooseOption(chooseBtn);
        return;
      }

      var deleteBtn = target.closest("[data-delete]");
      if (deleteBtn) {
        var parts = deleteBtn.dataset.delete.split("/");
        if (!confirm("确定删除 " + parts[1] + "？此操作会先备份当前数据。")) return;
        api("DELETE", "/api/" + parts[0] + "/" + parts[1])
          .then(function () { toast("已删除"); location.reload(); })
          .catch(function (error) { toast(error.message, true); });
        return;
      }

      if (target.closest("[data-refresh]")) location.reload();
      if (target.closest("[data-open-idea]")) ideaModal("");
      if (target.closest("[data-open-todo]")) todoModal("");
      if (target.closest("[data-open-decision]")) decisionModal("");
    });

    var fileInput = document.getElementById("import-file");
    if (fileInput) {
      fileInput.addEventListener("change", function () {
        var file = fileInput.files && fileInput.files[0];
        if (!file) return;
        if (!confirm("导入会用备份内容替换当前交互数据，确定继续？")) {
          fileInput.value = "";
          return;
        }
        var reader = new FileReader();
        reader.onload = function () {
          var parsed;
          try {
            parsed = JSON.parse(String(reader.result));
          } catch (error) {
            toast("文件不是合法 JSON", true);
            return;
          }
          api("POST", "/api/import", parsed)
            .then(function () { toast("导入完成"); location.reload(); })
            .catch(function (error) { toast(error.message, true); });
        };
        reader.readAsText(file);
      });
    }
  }

  /* -------------------------------------------------- 待决策：选定一个方案 */

  function chooseOption(button) {
    var recordId = button.dataset.choose;
    var optionKey = button.dataset.option;
    var optionLabel = button.dataset.optionLabel || optionKey;
    openModal({
      collection: "decisions",
      method: "PATCH",
      path: "/api/decisions/" + recordId,
      title: "选「" + optionLabel + "」",
      hint: "选定后会移入「已确认的项目决策」，与「我的意见」分开显示。",
      submitLabel: "确认选定",
      fields: [
        { name: "rationale", label: "理由（可选，但建议写）", type: "textarea",
          placeholder: "为什么选它、放弃了什么、有什么前提条件" }
      ],
      extra: function () {
        return { status: "decided", chosen: optionKey, author: "我" };
      }
    });
  }

  /* ------------------------------------------------------------ 全局按钮 */

  function globalIdeaButton() {
    var dock = document.querySelector(".idea-dock");
    if (dock) return; // 文档页已有整排按钮
    var button = el("button", "fab", "＋ 新设想");
    button.type = "button";
    button.title = "在这一页提交新设想";
    button.addEventListener("click", function () { ideaModal(""); });
    document.body.appendChild(button);
  }

  function keyboardShortcuts() {
    document.addEventListener("keydown", function (event) {
      if (event.key !== "/" || event.metaKey || event.ctrlKey) return;
      var tag = (event.target.tagName || "").toLowerCase();
      if (tag === "input" || tag === "textarea") return;
      var box = document.querySelector(".quicksearch input");
      if (box) {
        event.preventDefault();
        box.focus();
      }
    });
  }

  /* ---------------------------------------------------------------- 启动 */

  document.addEventListener("DOMContentLoaded", function () {
    decorateSections();
    bindInbox();
    globalIdeaButton();
    keyboardShortcuts();
  });
})();
