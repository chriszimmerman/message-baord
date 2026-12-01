function updateCharacterCounter(field: HTMLTextAreaElement): void {
  const counter = document.getElementById(field.dataset.characterCounter ?? "");
  if (counter) counter.textContent = `${field.value.length} / ${field.maxLength}`;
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

document.addEventListener("input", (event: Event) => {
  if (event.target instanceof HTMLTextAreaElement && event.target.matches("[data-character-counter]")) {
    updateCharacterCounter(event.target);
  }
});

document.addEventListener("click", (event: MouseEvent) => {
  if (!(event.target instanceof Element)) return;
  const button = event.target.closest<HTMLButtonElement>("button[data-format]");
  if (!button) return;
  const field = button.closest("form")?.querySelector<HTMLTextAreaElement>("textarea[data-markdown-editor]");
  if (field) formatSelection(field, button.dataset.format ?? "");
});