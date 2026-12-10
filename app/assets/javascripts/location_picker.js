const picker = document.querySelector("[data-location-picker]");
if (picker) {
  const select = picker.querySelector("select");
  const query = picker.querySelector("input[type=search]");
  const addPlace = picker.querySelector("[data-add-place]");
  const field = picker.querySelector("textarea");
  const feedback = picker.querySelector("[data-place-feedback]");
  const groups = Array.from(select.querySelectorAll("optgroup"));
  const prompt = select.options[0];
  picker.querySelector("[data-presets]").hidden = false;

  query.addEventListener("input", () => {
    const term = query.value.trim().toLowerCase();
    select.replaceChildren(prompt);
    addPlace.disabled = true;
    for (const group of groups) {
      const matches = group.cloneNode(false);
      for (const option of group.children) {
        if ((group.label + " " + option.text).toLowerCase().includes(term)) {
          matches.append(option.cloneNode(true));
        }
      }
      if (matches.children.length) select.append(matches);
    }
    feedback.textContent = select.options.length === 1 ? "No matches. Describe the place below." : "";
  });
  select.addEventListener("change", () => { addPlace.disabled = !select.value; });
  addPlace.addEventListener("click", () => {
    const place = select.value;
    if (!place) return;
    const lines = field.value.split(/\r?\n/).map(line => line.trim()).filter(Boolean);
    if (!lines.includes(place)) lines.push(place);
    field.value = lines.join("\n");
    feedback.textContent = place + " is in your report.";
    select.value = "";
    select.focus();
    addPlace.disabled = true;
  });
}
