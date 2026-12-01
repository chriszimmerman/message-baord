function updateCharacterCounter(field: HTMLTextAreaElement): void {
  const counter = document.getElementById(field.dataset.characterCounter ?? "");
  if (counter) counter.textContent = `${field.value.length} / ${field.maxLength}`;
}

function renderMarkdownPreview(field: HTMLTextAreaElement): void {
  const preview = document.getElementById(field.dataset.markdownPreview ?? "");
  if (!preview) return;

  preview.replaceChildren();
  if (!field.value) {
    preview.textContent = "Formatted preview appears here as you type.";
    return;
  }

  const tokens = /\*\*([^*\n]+)\*\*|(?<!\*)\*([^*\n]+)\*(?!\*)|__([^_\n]+)__|~~([^~\n]+)~~|\[([^\]\n]+)\]\(([^)\s]+)\)|(\r\n?|\n)/g;
  let lastIndex = 0;
  let match: RegExpExecArray | null;

  while ((match = tokens.exec(field.value)) !== null) {
    if (match.index > lastIndex) {
      preview.append(document.createTextNode(field.value.slice(lastIndex, match.index)));
    }

    let tag: keyof HTMLElementTagNameMap | null = null;
    let text = "";
    if (match[1]) {
      tag = "strong";
      text = match[1];
    } else if (match[2]) {
      tag = "em";
      text = match[2];
    } else if (match[3]) {
      tag = "u";
      text = match[3];
    } else if (match[4]) {
      tag = "del";
      text = match[4];
    } else if (match[5] && match[6]) {
      try {
        const url = new URL(match[6]);
        if (["http:", "https:"].includes(url.protocol) && url.hostname) {
          const link = document.createElement("a");
          link.href = url.href;
          link.rel = "nofollow noopener";
          link.textContent = match[5];
          preview.append(link);
        } else {
          preview.append(document.createTextNode(match[0]));
        }
      } catch {
        preview.append(document.createTextNode(match[0]));
      }
    } else if (match[7]) {
      preview.append(document.createElement("br"));
    }

    if (tag) {
      const element = document.createElement(tag);
      element.textContent = text;
      preview.append(element);
    }
    lastIndex = tokens.lastIndex;
  }

  if (lastIndex < field.value.length) {
    preview.append(document.createTextNode(field.value.slice(lastIndex)));
  }
}

function formatSelection(field: HTMLTextAreaElement, format: string): void {
  const start = field.selectionStart;
  const end = field.selectionEnd;
  const selection = field.value.slice(start, end);
  const wrappers: Record<string, [string, string]> = {
    bold: ["**", "**"],
    italic: ["*", "*"],
    underline: ["__", "__"],
    strikethrough: ["~~", "~~"],
  };

  if (format === "link") {
    const url = window.prompt("Enter a link URL (http:// or https://)");
    if (url === null) return;
    const label = selection || "link text";
    const replacement = `[${label}](${url.trim()})`;
    field.setRangeText(replacement, start, end, "select");
    field.setSelectionRange(start + 1, start + 1 + label.length);
  } else {
    const wrapper = wrappers[format];
    if (!wrapper) return;
    const selectedText = selection || "text";
    field.setRangeText(`${wrapper[0]}${selectedText}${wrapper[1]}`, start, end, "select");
    field.setSelectionRange(start + wrapper[0].length, start + wrapper[0].length + selectedText.length);
  }

  field.focus();
  field.dispatchEvent(new Event("input", { bubbles: true }));
}

document.querySelectorAll<HTMLTextAreaElement>("textarea[data-character-counter]").forEach(updateCharacterCounter);
document.querySelectorAll<HTMLTextAreaElement>("textarea[data-markdown-editor]").forEach(renderMarkdownPreview);

document.addEventListener("input", (event: Event) => {
  if (!(event.target instanceof HTMLTextAreaElement)) return;
  if (event.target.matches("[data-character-counter]")) updateCharacterCounter(event.target);
  if (event.target.matches("[data-markdown-editor]")) renderMarkdownPreview(event.target);
});

document.addEventListener("click", (event: MouseEvent) => {
  if (!(event.target instanceof Element)) return;
  const button = event.target.closest<HTMLButtonElement>("button[data-format]");
  if (!button) return;
  const field = button.closest("form")?.querySelector<HTMLTextAreaElement>("textarea[data-markdown-editor]");
  if (field) formatSelection(field, button.dataset.format ?? "");
});