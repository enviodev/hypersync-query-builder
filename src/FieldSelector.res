open QueryStructure
open TagSelector

type activeSection =
  | Block
  | Transaction
  | Log
  | Trace

let snakeToCamel = (input: string): string =>
  Js.String.split("_", input)
  ->Belt.Array.keep(s => s != "")
  ->Belt.Array.reduceWithIndex("", (acc, s, i) =>
    if i == 0 {
      acc ++ s
    } else {
      acc ++
      String.toUpperCase(Js.String.slice(~from=0, ~to_=1, s)) ++
      Js.String.slice(~from=1, ~to_=String.length(s), s)
    }
  )

let snakeToTitle = (input: string): string =>
  Js.String.split("_", input)
  ->Belt.Array.keep(s => s != "")
  ->Belt.Array.map(s =>
    String.toUpperCase(Js.String.slice(~from=0, ~to_=1, s)) ++
    Js.String.slice(~from=1, ~to_=String.length(s), s)
  )
  ->Array.join(" ")

let camelToSnake = (input: string): string => {
  let re = RegExp.fromString("[A-Z]", ~flags="g")
  Js.String.unsafeReplaceBy0(re, (matchPart, _, _) => "_" ++ String.toLowerCase(matchPart), input)
}

let blockFieldToSnakeCaseString = (field: blockField) => Obj.magic(field)
let transactionFieldToSnakeCaseString = (field: transactionField) => Obj.magic(field)
let logFieldToSnakeCaseString = (field: logField) => Obj.magic(field)
let traceFieldToSnakeCaseString = (field: traceField) => Obj.magic(field)

let blockFieldToCamelCaseString = field => snakeToCamel(blockFieldToSnakeCaseString(field))
let transactionFieldToCamelCaseString = field =>
  snakeToCamel(transactionFieldToSnakeCaseString(field))
let logFieldToCamelCaseString = field => snakeToCamel(logFieldToSnakeCaseString(field))
let traceFieldToCamelCaseString = field => snakeToCamel(traceFieldToSnakeCaseString(field))

let blockFieldToDisplayString = field => snakeToTitle(blockFieldToSnakeCaseString(field))
let transactionFieldToDisplayString = field =>
  snakeToTitle(transactionFieldToSnakeCaseString(field))
let logFieldToDisplayString = field => snakeToTitle(logFieldToSnakeCaseString(field))
let traceFieldToDisplayString = field => snakeToTitle(traceFieldToSnakeCaseString(field))

let blockFieldOptions = Array.map(QueryStructure.allBlockFields, field => (
  field,
  snakeToTitle(blockFieldToSnakeCaseString(field)),
))

let transactionFieldOptions = Array.map(QueryStructure.allTransactionFields, field => (
  field,
  snakeToTitle(transactionFieldToSnakeCaseString(field)),
))

let logFieldOptions = Array.map(QueryStructure.allLogFields, field => (
  field,
  snakeToTitle(logFieldToSnakeCaseString(field)),
))

let traceFieldOptions = Array.map(QueryStructure.allTraceFields, field => (
  field,
  snakeToTitle(traceFieldToSnakeCaseString(field)),
))

// One table's fields in Step 3: a row with the table name, how many fields
// are picked, and its actions, then the picked fields as chips.
module FieldGroup = {
  @react.component
  let make = (
    ~title: string,
    ~selectedCount: int,
    ~totalCount: int,
    ~onSelectAll: unit => unit,
    ~onClear: unit => unit,
    ~onAdd: unit => unit,
    ~children,
  ) => {
    let action = "inline-flex items-center rounded-md border border-slate-200 px-2.5 py-1 text-xs font-medium text-slate-700 transition-colors hover:border-slate-400 hover:text-slate-950"
    <div className="rounded-lg border border-slate-200 px-4 py-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-baseline gap-2">
          <h4 className="text-sm font-medium text-slate-900"> {title->React.string} </h4>
          <span className="text-xs text-slate-500">
            {(
              selectedCount == 0
                ? "None selected"
                : selectedCount == totalCount
                ? "All selected"
                : `${Int.toString(selectedCount)} of ${Int.toString(totalCount)}`
            )->React.string}
          </span>
        </div>
        <div className="flex items-center gap-2">
          {selectedCount < totalCount
            ? <button type_="button" onClick={_ => onAdd()} className=action>
                {"+ Add fields"->React.string}
              </button>
            : React.null}
          {selectedCount < totalCount
            ? <button type_="button" onClick={_ => onSelectAll()} className=action>
                {"Select all"->React.string}
              </button>
            : React.null}
          {selectedCount > 0
            ? <button type_="button" onClick={_ => onClear()} className=action>
                {"Clear"->React.string}
              </button>
            : React.null}
        </div>
      </div>
      {selectedCount > 0 ? <div className="mt-3"> children </div> : React.null}
    </div>
  }
}

@react.component
let make = (
  ~fieldSelection: fieldSelection,
  ~onFieldSelectionChange: fieldSelection => unit,
  ~tracesSupported: bool,
) => {
  let (active, setActive) = React.useState(() => None)
  let selectionPanelRef = React.useRef(Nullable.null)

  let scrollAndFlash: Dom.element => unit = %raw(`
    function(el) {
      el.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
      el.classList.add('field-selection-flash');
      setTimeout(function() {
        el.classList.remove('field-selection-flash');
      }, 700);
    }
  `)

  React.useEffect1(() => {
    switch active {
    | Some(_) =>
      let timerId: timeoutId = setTimeout(() => {
        switch Nullable.toOption(selectionPanelRef.current) {
        | Some(el) => scrollAndFlash(el)
        | None => ()
        }
      }, 50)
      Some(() => clearTimeout(timerId))
    | None => None
    }
  }, [active])
  let updateBlockFields = newFields => onFieldSelectionChange({...fieldSelection, block: newFields})
  let updateTransactionFields = newFields =>
    onFieldSelectionChange({...fieldSelection, transaction: newFields})
  let updateLogFields = newFields => onFieldSelectionChange({...fieldSelection, log: newFields})
  let updateTraceFields = newFields => onFieldSelectionChange({...fieldSelection, trace: newFields})

  let selectAllBlockFields = () => {
    let allFields = Array.map(blockFieldOptions, ((field, _)) => field)
    onFieldSelectionChange({...fieldSelection, block: allFields})
  }

  let clearAllBlockFields = () => {
    onFieldSelectionChange({...fieldSelection, block: []})
  }

  let selectAllTransactionFields = () => {
    let allFields = Array.map(transactionFieldOptions, ((field, _)) => field)
    onFieldSelectionChange({...fieldSelection, transaction: allFields})
  }

  let clearAllTransactionFields = () => {
    onFieldSelectionChange({...fieldSelection, transaction: []})
  }

  let selectAllLogFields = () => {
    let allFields = Array.map(logFieldOptions, ((field, _)) => field)
    onFieldSelectionChange({...fieldSelection, log: allFields})
  }

  let clearAllLogFields = () => {
    onFieldSelectionChange({...fieldSelection, log: []})
  }

  let selectAllTraceFields = () => {
    let allFields = Array.map(traceFieldOptions, ((field, _)) => field)
    onFieldSelectionChange({...fieldSelection, trace: allFields})
  }

  let clearAllTraceFields = () => {
    onFieldSelectionChange({...fieldSelection, trace: []})
  }

  <div>
    <div className="flex flex-col gap-3">
      <FieldGroup
        title="Block fields"
        selectedCount={Array.length(fieldSelection.block)}
        totalCount={Array.length(blockFieldOptions)}
        onSelectAll={() => selectAllBlockFields()}
        onClear={() => clearAllBlockFields()}
        onAdd={() => setActive(_ => Some(Block))}
      >
        <TagSelector
          title=""
          placeholder="Add field..."
          options={blockFieldOptions->Array.map(((v, l)) => {value: v, label: l})}
          selectedValues={fieldSelection.block}
          onSelectionChange={updateBlockFields}
          showInput={false}
        />
      </FieldGroup>
      <FieldGroup
        title="Transaction fields"
        selectedCount={Array.length(fieldSelection.transaction)}
        totalCount={Array.length(transactionFieldOptions)}
        onSelectAll={() => selectAllTransactionFields()}
        onClear={() => clearAllTransactionFields()}
        onAdd={() => setActive(_ => Some(Transaction))}
      >
        <TagSelector
          title=""
          placeholder="Add field..."
          options={transactionFieldOptions->Array.map(((v, l)) => {value: v, label: l})}
          selectedValues={fieldSelection.transaction}
          onSelectionChange={updateTransactionFields}
          showInput={false}
        />
      </FieldGroup>
      <FieldGroup
        title="Log fields"
        selectedCount={Array.length(fieldSelection.log)}
        totalCount={Array.length(logFieldOptions)}
        onSelectAll={() => selectAllLogFields()}
        onClear={() => clearAllLogFields()}
        onAdd={() => setActive(_ => Some(Log))}
      >
        <TagSelector
          title=""
          placeholder="Add field..."
          options={logFieldOptions->Array.map(((v, l)) => {value: v, label: l})}
          selectedValues={fieldSelection.log}
          onSelectionChange={updateLogFields}
          showInput={false}
        />
      </FieldGroup>
      {tracesSupported
        ? <FieldGroup
            title="Trace fields"
            selectedCount={Array.length(fieldSelection.trace)}
            totalCount={Array.length(traceFieldOptions)}
            onSelectAll={() => selectAllTraceFields()}
            onClear={() => clearAllTraceFields()}
            onAdd={() => setActive(_ => Some(Trace))}
          >
            <TagSelector
              title=""
              placeholder="Add field..."
              options={traceFieldOptions->Array.map(((v, l)) => {value: v, label: l})}
              selectedValues={fieldSelection.trace}
              onSelectionChange={updateTraceFields}
              showInput={false}
            />
          </FieldGroup>
        : React.null}
    </div>

    {switch active {
    | None => React.null
    | Some(section) =>
      <div
        ref={ReactDOM.Ref.domRef(selectionPanelRef)}
        className="mt-6 border border-gray-200 rounded-lg p-4"
      >
        <div className="mb-4">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-4">
              <button
                className={"text-sm px-3 py-1 rounded " ++ (
                  section == Block ? "bg-blue-50 text-blue-700" : "hover:bg-gray-50"
                )}
                onClick={_ => setActive(_ => Some(Block))}
              >
                {"Block"->React.string}
              </button>
              <button
                className={"text-sm px-3 py-1 rounded " ++ (
                  section == Transaction ? "bg-blue-50 text-blue-700" : "hover:bg-gray-50"
                )}
                onClick={_ => setActive(_ => Some(Transaction))}
              >
                {"Transaction"->React.string}
              </button>
              <button
                className={"text-sm px-3 py-1 rounded " ++ (
                  section == Log ? "bg-blue-50 text-blue-700" : "hover:bg-gray-50"
                )}
                onClick={_ => setActive(_ => Some(Log))}
              >
                {"Log"->React.string}
              </button>
              {tracesSupported
                ? <button
                    className={"text-sm px-3 py-1 rounded " ++ (
                      section == Trace ? "bg-blue-50 text-blue-700" : "hover:bg-gray-50"
                    )}
                    onClick={_ => setActive(_ => Some(Trace))}
                  >
                    {"Trace"->React.string}
                  </button>
                : React.null}
            </div>
            <button
              className="text-sm text-gray-500 hover:text-gray-700"
              onClick={_ => setActive(_ => None)}
            >
              {"Close"->React.string}
            </button>
          </div>
        </div>

        {switch section {
        | Block =>
          <TagSelector
            title=""
            placeholder="Search block fields..."
            options={blockFieldOptions->Array.map(((v, l)) => {value: v, label: l})}
            selectedValues={fieldSelection.block}
            onSelectionChange={updateBlockFields}
            onOpen={() => ()}
            onClose={() => ()}
            forceOpen={true}
            showSelectedChips={false}
          />
        | Transaction =>
          <TagSelector
            title=""
            placeholder="Search transaction fields..."
            options={transactionFieldOptions->Array.map(((v, l)) => {value: v, label: l})}
            selectedValues={fieldSelection.transaction}
            onSelectionChange={updateTransactionFields}
            onOpen={() => ()}
            onClose={() => ()}
            forceOpen={true}
            showSelectedChips={false}
          />
        | Log =>
          <TagSelector
            title=""
            placeholder="Search log fields..."
            options={logFieldOptions->Array.map(((v, l)) => {value: v, label: l})}
            selectedValues={fieldSelection.log}
            onSelectionChange={updateLogFields}
            onOpen={() => ()}
            onClose={() => ()}
            forceOpen={true}
            showSelectedChips={false}
          />
        | Trace =>
          <TagSelector
            title=""
            placeholder="Search trace fields..."
            options={traceFieldOptions->Array.map(((v, l)) => {value: v, label: l})}
            selectedValues={fieldSelection.trace}
            onSelectionChange={updateTraceFields}
            onOpen={() => ()}
            onClose={() => ()}
            forceOpen={true}
            showSelectedChips={false}
          />
        }}
      </div>
    }}
  </div>
}
