function updateCharacterCounter(field: HTMLTextAreaElement): void {
  const counter = document.getElementById(field.dataset.characterCounter ?? "");
  if (counter) counter.textContent = `${field.value.length} / ${field.maxLength}`;
}

document.querySelectorAll<HTMLTextAreaElement>("textarea[data-character-counter]").forEach(updateCharacterCounter);

document.addEventListener("input", (event: Event) => {
  if (event.target instanceof HTMLTextAreaElement && event.target.matches("[data-character-counter]")) {
    updateCharacterCounter(event.target);
  }
});