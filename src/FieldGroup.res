// One table's fields in Step 3: a row with the table name, how many fields
// are picked, and its actions, then the picked fields as chips. "Add fields"
// opens a searchable list of the remaining fields in the same row.
@react.component
let make = (
  ~title: string,
  ~options: array<TagSelector.selectOption<'a>>,
  ~selected: array<'a>,
  ~onChange: array<'a> => unit,
) => {
  let (isAdding, setIsAdding) = React.useState(() => false)
  let selectedCount = Array.length(selected)
  let totalCount = Array.length(options)
  let canAdd = selectedCount < totalCount
  let action = "inline-flex items-center rounded-md border border-slate-200 px-2.5 py-1 text-xs font-medium text-slate-700 transition-colors hover:border-slate-400 hover:text-slate-950"

  <div role="group" ariaLabel=title className="rounded-lg border border-slate-200 px-4 py-3">
    <div className="flex flex-wrap items-center justify-between gap-2">
      <div className="flex items-baseline gap-2">
        <h3 className="text-sm font-medium text-slate-900"> {title->React.string} </h3>
        <span className="text-xs text-slate-500">
          {(
            selectedCount == 0
              ? "None selected"
              : canAdd
              ? `${Int.toString(selectedCount)} of ${Int.toString(totalCount)}`
              : "All selected"
          )->React.string}
        </span>
      </div>
      <div className="flex items-center gap-2">
        {canAdd
          ? <>
              <button
                type_="button"
                onClick={_ => setIsAdding(prev => !prev)}
                ariaExpanded=isAdding
                className=action
              >
                {(isAdding ? "Done" : "+ Add fields")->React.string}
              </button>
              <button
                type_="button"
                onClick={_ => onChange(options->Array.map(o => o.value))}
                className=action
              >
                {"Select all"->React.string}
              </button>
            </>
          : React.null}
        {selectedCount > 0
          ? <button type_="button" onClick={_ => onChange([])} className=action>
              {"Clear"->React.string}
            </button>
          : React.null}
      </div>
    </div>
    {selectedCount > 0
      ? <div className="mt-3">
          <TagSelector
            title=""
            placeholder=""
            options
            selectedValues=selected
            onSelectionChange=onChange
            showInput=false
          />
        </div>
      : React.null}
    {isAdding && canAdd
      ? <div className="mt-3">
          <TagSelector
            title=""
            placeholder={`Search ${String.toLowerCase(title)}...`}
            options
            selectedValues=selected
            onSelectionChange=onChange
            onClose={() => setIsAdding(_ => false)}
            forceOpen=true
            showSelectedChips=false
          />
        </div>
      : React.null}
  </div>
}
