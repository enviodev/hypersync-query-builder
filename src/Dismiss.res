// Closes an open panel on Escape, or once a click or keyboard focus lands
// outside it. Escape also hands focus back to the button that opened it.
let listen: (Dom.element, unit => unit) => unit => unit = %raw(`
  function (root, close) {
    function onOutside(e) { if (!root.contains(e.target)) close(); }
    function onKey(e) {
      if (e.key !== "Escape") return;
      var trigger = root.querySelector("[aria-expanded]");
      if (trigger && root.contains(document.activeElement)) trigger.focus();
      close();
    }
    document.addEventListener("pointerdown", onOutside);
    document.addEventListener("focusin", onOutside);
    document.addEventListener("keydown", onKey);
    return function () {
      document.removeEventListener("pointerdown", onOutside);
      document.removeEventListener("focusin", onOutside);
      document.removeEventListener("keydown", onKey);
    };
  }
`)

// Put the returned ref on the element that holds both the button and the panel.
let use = (~isOpen: bool, ~onClose: unit => unit) => {
  let root = React.useRef(Nullable.null)
  React.useEffect1(() =>
    switch root.current->Nullable.toOption {
    | Some(el) if isOpen => Some(listen(el, onClose))
    | _ => None
    }
  , [isOpen])
  root
}
