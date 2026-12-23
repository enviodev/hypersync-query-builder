open QueryStructure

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

let blockFieldOptions = Array.map(QueryStructure.allBlockFields, field => {
  TagSelector.value: field,
  label: snakeToTitle(blockFieldToSnakeCaseString(field)),
})

let transactionFieldOptions = Array.map(QueryStructure.allTransactionFields, field => {
  TagSelector.value: field,
  label: snakeToTitle(transactionFieldToSnakeCaseString(field)),
})

let logFieldOptions = Array.map(QueryStructure.allLogFields, field => {
  TagSelector.value: field,
  label: snakeToTitle(logFieldToSnakeCaseString(field)),
})

let traceFieldOptions = Array.map(QueryStructure.allTraceFields, field => {
  TagSelector.value: field,
  label: snakeToTitle(traceFieldToSnakeCaseString(field)),
})

@react.component
let make = (
  ~fieldSelection: fieldSelection,
  ~onFieldSelectionChange: fieldSelection => unit,
  ~tracesSupported: bool,
) =>
  <div className="flex flex-col gap-3">
    <FieldGroup
      title="Block fields"
      options=blockFieldOptions
      selected=fieldSelection.block
      onChange={block => onFieldSelectionChange({...fieldSelection, block})}
    />
    <FieldGroup
      title="Transaction fields"
      options=transactionFieldOptions
      selected=fieldSelection.transaction
      onChange={transaction => onFieldSelectionChange({...fieldSelection, transaction})}
    />
    <FieldGroup
      title="Log fields"
      options=logFieldOptions
      selected=fieldSelection.log
      onChange={log => onFieldSelectionChange({...fieldSelection, log})}
    />
    {tracesSupported
      ? <FieldGroup
          title="Trace fields"
          options=traceFieldOptions
          selected=fieldSelection.trace
          onChange={trace => onFieldSelectionChange({...fieldSelection, trace})}
        />
      : React.null}
  </div>
