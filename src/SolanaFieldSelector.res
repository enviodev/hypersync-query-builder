open SolanaQueryStructure

let blockOptions: array<TagSelector.selectOption<blockField>> = allBlockFields->Array.map(f => {
  TagSelector.value: f,
  label: snakeToTitle(blockFieldToSnake(f)),
})

let transactionOptions: array<
  TagSelector.selectOption<transactionField>,
> = allTransactionFields->Array.map(f => {
  TagSelector.value: f,
  label: snakeToTitle(transactionFieldToSnake(f)),
})

let instructionOptions: array<
  TagSelector.selectOption<instructionField>,
> = allInstructionFields->Array.map(f => {
  TagSelector.value: f,
  label: snakeToTitle(instructionFieldToSnake(f)),
})

let logOptions: array<TagSelector.selectOption<logField>> = allLogFields->Array.map(f => {
  TagSelector.value: f,
  label: snakeToTitle(logFieldToSnake(f)),
})

let accountActivityOptions: array<
  TagSelector.selectOption<accountActivityField>,
> = allAccountActivityFields->Array.map(f => {
  TagSelector.value: f,
  label: snakeToTitle(accountActivityFieldToSnake(f)),
})

let rewardOptions: array<TagSelector.selectOption<rewardField>> = allRewardFields->Array.map(f => {
  TagSelector.value: f,
  label: snakeToTitle(rewardFieldToSnake(f)),
})

@react.component
let make = (~fieldSelection: fieldSelection, ~onFieldSelectionChange: fieldSelection => unit) =>
  <div className="flex flex-col gap-3">
    <p className="text-xs text-slate-500">
      {"Field selection also drives the joins: a table with no columns selected returns no rows, and selecting columns of a related table (say transactions next to an instruction filter) pulls the rows that relate to what the filters matched."->React.string}
    </p>
    <FieldGroup
      title="Block fields"
      options=blockOptions
      selected=fieldSelection.block
      onChange={block => onFieldSelectionChange({...fieldSelection, block})}
    />
    <FieldGroup
      title="Transaction fields"
      options=transactionOptions
      selected=fieldSelection.transaction
      onChange={transaction => onFieldSelectionChange({...fieldSelection, transaction})}
    />
    <FieldGroup
      title="Instruction call fields"
      options=instructionOptions
      selected=fieldSelection.instructionCall
      onChange={instructionCall => onFieldSelectionChange({...fieldSelection, instructionCall})}
    />
    <FieldGroup
      title="Log fields"
      options=logOptions
      selected=fieldSelection.log
      onChange={log => onFieldSelectionChange({...fieldSelection, log})}
    />
    <FieldGroup
      title="Account activity fields"
      options=accountActivityOptions
      selected=fieldSelection.accountActivity
      onChange={accountActivity => onFieldSelectionChange({...fieldSelection, accountActivity})}
    />
    <FieldGroup
      title="Reward fields"
      options=rewardOptions
      selected=fieldSelection.reward
      onChange={reward => onFieldSelectionChange({...fieldSelection, reward})}
    />
  </div>
