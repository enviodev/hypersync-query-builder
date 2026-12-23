open SolanaQueryStructure

// Common Solana Programs
let tokenProgramId = "TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA"
let token2022ProgramId = "TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb"
let systemProgramId = "11111111111111111111111111111111"
let computeBudgetProgramId = "ComputeBudget111111111111111111111111111111"
let orcaWhirlpoolProgramId = "whirLbMiicVdio4qvUfM5KAg6Ct8VwpYzGff3uctyCc"
let jupiterV6ProgramId = "JUP6LkbZbjS1jKKwapdHNy74zcZ3tLUZoi5QNyVTaV4"

// Anchor 8-byte discriminator for Whirlpool's `swap` instruction
let whirlpoolSwapD8 = "0xf8c69e91e17587c8"

// Demo fee payer used when the user has not entered one
let demoFeePayer = "MfDuWeqSHEqTFVYZ7LoexgAK9dxk7cy4DFJWjWMGVWa"

// Looks like a base58 Solana pubkey (32-44 base58 chars)
let looksLikePubkey = (s: string): bool => {
  let len = String.length(s)
  if len < 32 || len > 44 {
    false
  } else {
    let re = RegExp.fromString("^[1-9A-HJ-NP-Za-km-z]+$")
    RegExp.test(re, s)
  }
}

@react.component
let make = (~bearerToken: option<string>, ~onTokenSubmit: string => unit) => {
  let defaultQuery = (): query => {
    fromSlot: 0,
    toSlot: None,
    instructionCalls: None,
    transactions: None,
    logs: None,
    accountActivity: None,
    includeAllBlocks: None,
    fieldSelection: emptyFieldSelection,
    maxNumBlocks: Some(10),
    maxNumTransactions: Some(10),
    maxNumInstructions: Some(50),
    maxNumLogs: Some(50),
    maxNumAccountActivity: Some(50),
  }

  let (query, setQuery) = React.useState(() => defaultQuery())
  let (expandedFilterKey, setExpandedFilterKey) = React.useState(() => None)
  let (currentHead, setCurrentHead) = React.useState(() => None)
  let (quickStartFeePayer, setQuickStartFeePayer) = React.useState(() => "")
  let (endpointUrl, setEndpointUrl) = React.useState(() => defaultEndpoint)
  let historyFloorSlot = historyFloorFor(endpointUrl)

  // Fetch the selected endpoint's head so users can pick a sensible from_slot.
  // The head is cleared first so a switch never shows the previous endpoint's value,
  // and a late response from a superseded endpoint is dropped.
  React.useEffect1(() => {
    let cancelled = ref(false)
    setCurrentHead(_ => None)
    let load = async () => {
      try {
        open Fetch
        let response = await fetchSimple(`${endpointUrl}/height`)
        let text = await response->Response.text
        switch Int.fromString(String.trim(text)) {
        | Some(n) if !cancelled.contents =>
          setCurrentHead(_ => Some(n))
          // A from_slot of 0 is below every endpoint's history floor, where the server
          // returns no data and does not error: with a bounded range next_slot comes
          // back equal to from_slot (the cursor stalls), and with an open-ended one it
          // jumps to the floor. Seed a usable default instead.
          setQuery(prev => prev.fromSlot === 0 ? {...prev, fromSlot: n - 100} : prev)
        | _ => ()
        }
      } catch {
      | _ => ()
      }
    }
    load()->ignore
    Some(() => cancelled := true)
  }, [endpointUrl])

  let toggleFilter = key =>
    setExpandedFilterKey(prev =>
      switch prev {
      | Some(p) => p === key ? None : Some(key)
      | None => Some(key)
      }
    )

  let resetBuilder = () => {
    setExpandedFilterKey(_ => None)
    setQuickStartFeePayer(_ => "")
    setQuery(_ => defaultQuery())
  }

  // Filter management
  let addInstructionFilter = () => {
    let newIndex = query.instructionCalls->Option.getOr([])->Array.length
    setQuery(prev => {
      ...prev,
      instructionCalls: Some(
        Array.concat(prev.instructionCalls->Option.getOr([]), [emptyInstructionSelection]),
      ),
    })
    setExpandedFilterKey(_ => Some(`instruction-${Int.toString(newIndex)}`))
  }

  let updateInstructionFilter = (index, newFilter) =>
    setQuery(prev => {
      let cur = prev.instructionCalls->Option.getOr([])
      let next = Array.mapWithIndex(cur, (f, i) => i === index ? newFilter : f)
      {...prev, instructionCalls: Some(next)}
    })

  let removeInstructionFilter = index => {
    setQuery(prev => {
      let cur = prev.instructionCalls->Option.getOr([])
      let next = Belt.Array.keepWithIndex(cur, (_, i) => i !== index)
      {...prev, instructionCalls: Array.length(next) > 0 ? Some(next) : None}
    })
    let key = `instruction-${Int.toString(index)}`
    setExpandedFilterKey(prev => prev === Some(key) ? None : prev)
  }

  let addTransactionFilter = () => {
    let newIndex = query.transactions->Option.getOr([])->Array.length
    setQuery(prev => {
      ...prev,
      transactions: Some(
        Array.concat(prev.transactions->Option.getOr([]), [emptyTransactionSelection]),
      ),
    })
    setExpandedFilterKey(_ => Some(`transaction-${Int.toString(newIndex)}`))
  }

  let updateTransactionFilter = (index, newFilter) =>
    setQuery(prev => {
      let cur = prev.transactions->Option.getOr([])
      let next = Array.mapWithIndex(cur, (f, i) => i === index ? newFilter : f)
      {...prev, transactions: Some(next)}
    })

  let removeTransactionFilter = index => {
    setQuery(prev => {
      let cur = prev.transactions->Option.getOr([])
      let next = Belt.Array.keepWithIndex(cur, (_, i) => i !== index)
      {...prev, transactions: Array.length(next) > 0 ? Some(next) : None}
    })
    let key = `transaction-${Int.toString(index)}`
    setExpandedFilterKey(prev => prev === Some(key) ? None : prev)
  }

  let addLogFilter = () => {
    let newIndex = query.logs->Option.getOr([])->Array.length
    setQuery(prev => {
      ...prev,
      logs: Some(Array.concat(prev.logs->Option.getOr([]), [emptyLogSelection])),
    })
    setExpandedFilterKey(_ => Some(`log-${Int.toString(newIndex)}`))
  }

  let updateLogFilter = (index, newFilter) =>
    setQuery(prev => {
      let cur = prev.logs->Option.getOr([])
      let next = Array.mapWithIndex(cur, (f, i) => i === index ? newFilter : f)
      {...prev, logs: Some(next)}
    })

  let removeLogFilter = index => {
    setQuery(prev => {
      let cur = prev.logs->Option.getOr([])
      let next = Belt.Array.keepWithIndex(cur, (_, i) => i !== index)
      {...prev, logs: Array.length(next) > 0 ? Some(next) : None}
    })
    let key = `log-${Int.toString(index)}`
    setExpandedFilterKey(prev => prev === Some(key) ? None : prev)
  }

  let updateFieldSelection = newFields => setQuery(prev => {...prev, fieldSelection: newFields})

  // Joins follow field_selection, so "also return table X" just means "give table X
  // some columns". This is what the removed include_* booleans were pretending to do.
  let includeTableFields = (table: joinTable) =>
    setQuery(prev => {...prev, fieldSelection: withTableDefaults(prev.fieldSelection, table)})

  let currentTables = selectedTables(query.fieldSelection)

  // Account activity filter management
  let addAccountActivityFilter = () => {
    let newIndex = query.accountActivity->Option.getOr([])->Array.length
    setQuery(prev => {
      ...prev,
      accountActivity: Some(
        Array.concat(prev.accountActivity->Option.getOr([]), [emptyAccountActivitySelection]),
      ),
    })
    setExpandedFilterKey(_ => Some(`account-activity-${Int.toString(newIndex)}`))
  }

  let updateAccountActivityFilter = (index, newFilter) =>
    setQuery(prev => {
      let cur = prev.accountActivity->Option.getOr([])
      let next = Array.mapWithIndex(cur, (f, i) => i === index ? newFilter : f)
      {...prev, accountActivity: Some(next)}
    })

  let removeAccountActivityFilter = index => {
    setQuery(prev => {
      let cur = prev.accountActivity->Option.getOr([])
      let next = Belt.Array.keepWithIndex(cur, (_, i) => i !== index)
      {...prev, accountActivity: Array.length(next) > 0 ? Some(next) : None}
    })
    let key = `account-activity-${Int.toString(index)}`
    setExpandedFilterKey(prev => prev === Some(key) ? None : prev)
  }

  // Quick start presets
  let applyPresetSplTokenTransfers = () => {
    let from = switch currentHead {
    | Some(h) => h - 5
    | None => historyFloorSlot
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 5),
      instructionCalls: Some([
        {
          ...emptyInstructionSelection,
          executingAccount: Some([tokenProgramId]),
          d1: Some(["0x03"]),
        },
      ]),
      fieldSelection: {
        ...emptyFieldSelection,
        block: [Slot, Blockhash, BlockTime],
        transaction: [Slot, TransactionIndex, Signatures, FeePayer, Success, Fee],
        instructionCall: [Slot, TransactionIndex, ExecutingAccount, Data, A0, A1, A2, D1],
      },
      maxNumBlocks: Some(5),
      maxNumTransactions: Some(50),
      maxNumInstructions: Some(100),
    })
    setExpandedFilterKey(_ => Some("instruction-0"))
  }

  let applyPresetSystemTransfers = () => {
    let from = switch currentHead {
    | Some(h) => h - 5
    | None => historyFloorSlot
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 5),
      instructionCalls: Some([
        {
          ...emptyInstructionSelection,
          executingAccount: Some([systemProgramId]),
          d4: Some(["0x02000000"]),
        },
      ]),
      fieldSelection: {
        ...emptyFieldSelection,
        block: [Slot, Blockhash, BlockTime],
        transaction: [Slot, TransactionIndex, Signatures, FeePayer, Success],
        instructionCall: [Slot, TransactionIndex, ExecutingAccount, Data, A0, A1, D4],
      },
      maxNumBlocks: Some(5),
      maxNumTransactions: Some(50),
      maxNumInstructions: Some(100),
    })
    setExpandedFilterKey(_ => Some("instruction-0"))
  }

  // include_all_blocks pulls every block in the slot range. Combined with a wide
  // field_selection (account_activity in particular) even a few slots are many MB,
  // so keep the range tight by default.
  let applyPresetAllBlocks = () => {
    let from = switch currentHead {
    | Some(h) => h - 2
    | None => historyFloorSlot
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 2),
      includeAllBlocks: Some(true),
      fieldSelection: {
        ...emptyFieldSelection,
        block: [Slot, Blockhash, ParentSlot, BlockTime, BlockHeight],
      },
      maxNumBlocks: Some(2),
    })
  }

  // Token-2022 transfers - same d1 byte as classic SPL Token, but a different program ID.
  // Useful for showing devs the modern alternative to TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA.
  let applyPresetToken2022Transfers = () => {
    let from = switch currentHead {
    | Some(h) => h - 5
    | None => historyFloorSlot
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 5),
      instructionCalls: Some([
        {
          ...emptyInstructionSelection,
          executingAccount: Some([token2022ProgramId]),
          d1: Some(["0x03"]),
        },
      ]),
      fieldSelection: {
        ...emptyFieldSelection,
        block: [Slot, Blockhash, BlockTime],
        transaction: [Slot, TransactionIndex, Signatures, FeePayer, Success, Fee],
        instructionCall: [Slot, TransactionIndex, ExecutingAccount, Data, A0, A1, A2, D1],
      },
      maxNumBlocks: Some(5),
      maxNumTransactions: Some(50),
      maxNumInstructions: Some(100),
    })
    setExpandedFilterKey(_ => Some("instruction-0"))
  }

  // Orca Whirlpool swaps - Anchor program filtered by its 8-byte swap discriminator.
  let applyPresetWhirlpoolSwaps = () => {
    let from = switch currentHead {
    | Some(h) => h - 5
    | None => historyFloorSlot
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 5),
      instructionCalls: Some([
        {
          ...emptyInstructionSelection,
          executingAccount: Some([orcaWhirlpoolProgramId]),
          d8: Some([whirlpoolSwapD8]),
        },
      ]),
      fieldSelection: {
        ...emptyFieldSelection,
        block: [Slot, Blockhash, BlockTime],
        transaction: [Slot, TransactionIndex, Signatures, FeePayer, Success, Err, Fee],
        instructionCall: [
          Slot,
          TransactionIndex,
          InstructionAddress,
          ExecutingAccount,
          AccountArguments,
          Data,
          D8,
          IsInner,
        ],
      },
      maxNumBlocks: Some(5),
      maxNumTransactions: Some(50),
      maxNumInstructions: Some(100),
    })
    setExpandedFilterKey(_ => Some("instruction-0"))
  }

  // Multi-DEX OR - two separate instruction_calls[] entries combine with OR semantics.
  // Each entry only sets executing_account, so any ix from either Jupiter v6 or Whirlpool matches.
  let applyPresetJupiterOrOrca = () => {
    let from = switch currentHead {
    | Some(h) => h - 3
    | None => historyFloorSlot
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 3),
      instructionCalls: Some([
        {
          ...emptyInstructionSelection,
          executingAccount: Some([jupiterV6ProgramId]),
        },
        {
          ...emptyInstructionSelection,
          executingAccount: Some([orcaWhirlpoolProgramId]),
        },
      ]),
      fieldSelection: {
        ...emptyFieldSelection,
        block: [Slot, Blockhash, BlockTime],
        transaction: [Slot, TransactionIndex, Signatures, FeePayer, Success, Fee],
        instructionCall: [
          Slot,
          TransactionIndex,
          InstructionAddress,
          ExecutingAccount,
          Data,
          D8,
          IsInner,
        ],
      },
      maxNumBlocks: Some(3),
      maxNumTransactions: Some(50),
      maxNumInstructions: Some(150),
    })
    setExpandedFilterKey(_ => Some("instruction-0"))
  }

  // Failed transactions - transaction-side filter using success: false.
  // Only transaction columns are selected: the server's trim policy keeps no
  // instruction rows for failed transactions, so an instruction table would be empty.
  let applyPresetFailedTransactions = () => {
    let from = switch currentHead {
    | Some(h) => h - 3
    | None => historyFloorSlot
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 3),
      transactions: Some([
        {
          ...emptyTransactionSelection,
          success: Some(false),
        },
      ]),
      fieldSelection: {
        ...emptyFieldSelection,
        block: [Slot, Blockhash, BlockTime],
        transaction: [
          Slot,
          TransactionIndex,
          Signatures,
          FeePayer,
          Success,
          Err,
          Fee,
          ComputeUnitsConsumed,
        ],
      },
      maxNumBlocks: Some(3),
      maxNumTransactions: Some(50),
    })
    setExpandedFilterKey(_ => Some("transaction-0"))
  }

  // Transactions by fee payer - inverse direction. Filter on the transactions table;
  // selecting instruction_call columns pulls the instructions of those transactions.
  let applyPresetTxnsByFeePayer = () => {
    let from = switch currentHead {
    | Some(h) => h - 50
    | None => historyFloorSlot
    }
    let payer = if looksLikePubkey(quickStartFeePayer) {
      quickStartFeePayer
    } else {
      demoFeePayer
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 50),
      transactions: Some([
        {
          ...emptyTransactionSelection,
          feePayer: Some([payer]),
        },
      ]),
      fieldSelection: {
        ...emptyFieldSelection,
        block: [Slot, Blockhash, BlockTime],
        transaction: [
          Slot,
          TransactionIndex,
          Signatures,
          FeePayer,
          Success,
          Err,
          Fee,
          ComputeUnitsConsumed,
        ],
        instructionCall: [
          Slot,
          TransactionIndex,
          InstructionAddress,
          ExecutingAccount,
          AccountArguments,
          Data,
          D8,
        ],
      },
      maxNumBlocks: Some(50),
      maxNumTransactions: Some(50),
      maxNumInstructions: Some(500),
    })
    setExpandedFilterKey(_ => Some("transaction-0"))
  }

  // Every account activity row in a tight range: an empty selection matches all.
  // There is no include_account_activity flag any more.
  let applyPresetAccountActivity = () => {
    let from = switch currentHead {
    | Some(h) => h - 1
    | None => historyFloorSlot
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 1),
      accountActivity: Some([emptyAccountActivitySelection]),
      fieldSelection: {
        ...emptyFieldSelection,
        accountActivity: defaultAccountActivityFields,
      },
      maxNumAccountActivity: Some(200),
    })
    setExpandedFilterKey(_ => Some("account-activity-0"))
  }

  // Everything a wallet touched. `account` is the wallet on native rows but the token
  // account on token rows, so this needs two selections: account = W OR owner = W.
  let applyPresetWalletActivity = () => {
    let from = switch currentHead {
    | Some(h) => h - 50
    | None => historyFloorSlot
    }
    let wallet = if looksLikePubkey(quickStartFeePayer) {
      quickStartFeePayer
    } else {
      demoFeePayer
    }
    setQuery(_ => {
      ...defaultQuery(),
      fromSlot: from,
      toSlot: Some(from + 50),
      accountActivity: Some([
        {...emptyAccountActivitySelection, account: Some([wallet])},
        {...emptyAccountActivitySelection, owner: Some([wallet])},
      ]),
      fieldSelection: {
        ...emptyFieldSelection,
        transaction: [Slot, TransactionIndex, TransactionId, FeePayer, Success],
        accountActivity: allAccountActivityFields,
      },
      maxNumAccountActivity: Some(200),
      maxNumTransactions: Some(50),
    })
    setExpandedFilterKey(_ => Some("account-activity-0"))
  }

  let totalFilters =
    Array.length(query.instructionCalls->Option.getOr([])) +
    Array.length(query.transactions->Option.getOr([])) +
    Array.length(query.logs->Option.getOr([])) +
    Array.length(query.accountActivity->Option.getOr([]))

  let totalFields = {
    let {block, transaction, instructionCall, log, accountActivity, reward} = query.fieldSelection
    Array.length(block) +
    Array.length(transaction) +
    Array.length(instructionCall) +
    Array.length(log) +
    Array.length(accountActivity) +
    Array.length(reward)
  }

  <>
    {!AuthToken.isValidToken(bearerToken)
      ? <TokenPrompt onTokenSubmit={onTokenSubmit} />
      : React.null}
    <main className="flex-1">
      // Preview notice, in the page's own card style.
      <div className="mx-auto w-full max-w-7xl px-3 pt-4">
        <div
          className="mx-0 flex flex-wrap items-center gap-x-3 gap-y-1 rounded-lg border border-slate-200 bg-white px-4 py-3 text-sm text-slate-600 lg:mx-4"
        >
          <span
            className="rounded-full border border-amber-200 bg-amber-50 px-2 py-0.5 text-xs font-medium text-amber-700"
          >
            {"Preview"->React.string}
          </span>
          <span className="flex-1">
            {"Solana support is in preview: the schema, endpoints and behaviour may change, and the slot history will grow over time. Questions or feedback? Ask on "->React.string}
            <a
              href="https://discord.com/invite/envio"
              target="_blank"
              rel="noopener noreferrer"
              className="font-medium text-slate-900 underline hover:text-slate-700"
            >
              {"Discord"->React.string}
            </a>
            {"."->React.string}
          </span>
        </div>
      </div>

      <div className="mx-auto flex h-full w-full max-w-7xl flex-col px-3 lg:flex-row">
        // Left Column - Builder
        <div className="w-full lg:w-1/2">
          <div className="py-3 lg:p-4 lg:pr-2">
            <div className="space-y-4">
              // Section 1: Configuration
              <div className="bg-white rounded-xl p-4 sm:p-6 border border-slate-200 shadow-sm">
                <div className="mb-4 flex items-start">
                  <div className="flex-1">
                    <h3 className="flex items-center gap-3 text-lg font-semibold text-slate-900">
                      <span
                        className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full border border-slate-300 text-xs font-semibold text-slate-900"
                        ariaLabel="Step 1"
                      >
                        {"1"->React.string}
                      </span>
                      {"Network and slot range"->React.string}
                    </h3>
                    <p className="mt-1 pl-10 text-sm text-slate-600">
                      {"Pick an endpoint and a slot range"->React.string}
                    </p>
                  </div>
                  <button
                    onClick={_ => resetBuilder()}
                    className="ml-4 shrink-0 self-start inline-flex items-center px-3 py-1.5 text-xs font-medium text-slate-600 hover:text-slate-900 bg-slate-100 hover:bg-slate-200 rounded-lg border border-slate-200 transition-colors"
                  >
                    {"Reset"->React.string}
                  </button>
                </div>

                <div className="mb-4">
                  <div className="flex flex-wrap gap-2 mb-2">
                    {endpoints
                    ->Array.map(ep => {
                      let isActive = ep.host === endpointUrl
                      <button
                        key={ep.host}
                        onClick={_ => setEndpointUrl(_ => ep.host)}
                        ariaPressed={isActive ? #"true" : #"false"}
                        title={ep.note}
                        className={`px-3 py-1.5 text-xs font-medium rounded-lg border transition-colors ${isActive
                            ? "bg-slate-800 text-white border-slate-800"
                            : "bg-white text-slate-700 border-slate-200 hover:bg-slate-50"}`}
                      >
                        {ep.label->React.string}
                      </button>
                    })
                    ->React.array}
                  </div>
                  <div className="px-3 py-2 rounded-md bg-blue-50 border border-blue-200">
                    <div className="flex items-center justify-between">
                      <div className="text-xs text-blue-700 font-mono">
                        {endpointUrl->React.string}
                      </div>
                      {switch currentHead {
                      | Some(h) =>
                        <span className="text-xs text-blue-700">
                          {`current head: slot ${Int.toString(h)}`->React.string}
                        </span>
                      | None =>
                        <span className="text-xs text-blue-700">
                          {"loading head..."->React.string}
                        </span>
                      }}
                    </div>
                    {switch endpoints->Array.find(ep => ep.host === endpointUrl) {
                    | Some(ep) =>
                      <p className="mt-1 text-[11px] text-blue-800"> {ep.note->React.string} </p>
                    | None => React.null
                    }}
                    <p className="mt-1 text-[11px] text-blue-800">
                      {`History starts at slot ${Int.toString(
                          historyFloorSlot,
                        )}. Below that you get no data and no error: a range bounded under the floor comes back empty with next_slot equal to your from_slot, so paging stalls, and an open-ended one jumps to the floor.`->React.string}
                    </p>
                  </div>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 mb-4">
                  <div>
                    <label className="block text-xs font-medium text-slate-700 mb-1">
                      {"From slot"->React.string}
                    </label>
                    <input
                      type_="number"
                      value={Int.toString(query.fromSlot)}
                      onChange={e => {
                        let target = ReactEvent.Form.target(e)
                        let v = Int.fromString(target["value"])->Option.getOr(0)
                        setQuery(prev => {...prev, fromSlot: v})
                      }}
                      className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-slate-500"
                      placeholder="0"
                    />
                    {switch currentHead {
                    | Some(h) =>
                      <button
                        onClick={_ => setQuery(prev => {...prev, fromSlot: h - 100})}
                        className="mt-1 text-xs text-blue-600 hover:text-blue-800"
                      >
                        {`Use head - 100 (${Int.toString(h - 100)})`->React.string}
                      </button>
                    | None => React.null
                    }}
                  </div>
                  <div>
                    <label className="block text-xs font-medium text-slate-700 mb-1">
                      {"To slot (optional)"->React.string}
                    </label>
                    <input
                      type_="number"
                      value={switch query.toSlot {
                      | Some(s) => Int.toString(s)
                      | None => ""
                      }}
                      onChange={e => {
                        let target = ReactEvent.Form.target(e)
                        let value = target["value"]
                        setQuery(prev => {
                          ...prev,
                          toSlot: value === "" ? None : Int.fromString(value),
                        })
                      }}
                      className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-slate-500"
                      placeholder="Latest slot"
                    />
                  </div>
                </div>

                <p className="text-[11px] text-slate-500 mb-2">
                  {"The max_num_* knobs are approximate server-side bounds, not exact caps: a response can overshoot them."->React.string}
                </p>
                <div className="grid grid-cols-2 sm:grid-cols-3 gap-3 mb-4">
                  {[
                    (
                      "max_num_blocks",
                      query.maxNumBlocks,
                      n => setQuery(prev => {...prev, maxNumBlocks: n}),
                    ),
                    (
                      "max_num_transactions",
                      query.maxNumTransactions,
                      n => setQuery(prev => {...prev, maxNumTransactions: n}),
                    ),
                    (
                      "max_num_instructions",
                      query.maxNumInstructions,
                      n => setQuery(prev => {...prev, maxNumInstructions: n}),
                    ),
                    (
                      "max_num_logs",
                      query.maxNumLogs,
                      n => setQuery(prev => {...prev, maxNumLogs: n}),
                    ),
                    (
                      "max_num_account_activity",
                      query.maxNumAccountActivity,
                      n => setQuery(prev => {...prev, maxNumAccountActivity: n}),
                    ),
                  ]
                  ->Array.map(((label, value, onSet)) =>
                    <div key={label}>
                      <label className="block text-xs font-medium text-slate-700 mb-1">
                        {label->React.string}
                      </label>
                      <input
                        type_="number"
                        value={switch value {
                        | Some(v) => Int.toString(v)
                        | None => ""
                        }}
                        onChange={e => {
                          let target = ReactEvent.Form.target(e)
                          let v = target["value"]
                          onSet(v === "" ? None : Int.fromString(v))
                        }}
                        className="w-full px-2 py-1.5 border border-slate-300 rounded-lg text-xs focus:outline-none focus:ring-2 focus:ring-slate-500"
                        placeholder="none"
                      />
                    </div>
                  )
                  ->React.array}
                </div>

                <div>
                  <label className="inline-flex items-center text-xs text-slate-700 cursor-pointer">
                    <input
                      type_="checkbox"
                      checked={query.includeAllBlocks->Option.getOr(false)}
                      onChange={e => {
                        let target = ReactEvent.Form.target(e)
                        setQuery(prev => {
                          ...prev,
                          includeAllBlocks: target["checked"] ? Some(true) : None,
                        })
                      }}
                      className="mr-2"
                    />
                    {"include_all_blocks (return every block in range)"->React.string}
                  </label>
                </div>

                // Quick Start
                <div className="mt-5">
                  <p className="mb-2 text-xs font-medium text-slate-600">
                    {"Or start from a template. Each one shows a different filter pattern."->React.string}
                  </p>
                  <div className="flex flex-wrap gap-2">
                    <button
                      onClick={_ => applyPresetSplTokenTransfers()}
                      title="SPL Token Transfer ix - filtered by program_id and the 1-byte d1 discriminator"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"SPL Token Transfers (d1)"->React.string}
                    </button>
                    <button
                      onClick={_ => applyPresetToken2022Transfers()}
                      title="Token-2022 Transfer ix - same d1 byte, different program ID"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"Token-2022 Transfers (d1)"->React.string}
                    </button>
                    <button
                      onClick={_ => applyPresetSystemTransfers()}
                      title="System Program transfer (lamports) - native programs use 4-byte LE u32 indices"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"System SOL transfers (d4)"->React.string}
                    </button>
                    <button
                      onClick={_ => applyPresetWhirlpoolSwaps()}
                      title="Orca Whirlpool swap - Anchor programs use 8-byte hash discriminators"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"Whirlpool swaps (d8 Anchor)"->React.string}
                    </button>
                    <button
                      onClick={_ => applyPresetJupiterOrOrca()}
                      title="Two entries in the instruction_calls[] array combine with OR semantics"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"Jupiter OR Orca (multi-filter OR)"->React.string}
                    </button>
                    <button
                      onClick={_ => applyPresetFailedTransactions()}
                      title="Filter on the transactions table by success: false. No instruction rows are kept for failed transactions, so only transaction columns are selected"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"Failed transactions"->React.string}
                    </button>
                    <button
                      onClick={_ => applyPresetTxnsByFeePayer()}
                      title="Inverse direction - filter txs by fee_payer; selecting instruction columns pulls their instructions"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"Txns by fee payer"->React.string}
                    </button>
                    <button
                      onClick={_ => applyPresetAccountActivity()}
                      title="account_activity: [{}] - an empty selection returns every activity row in the range"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"All account activity"->React.string}
                    </button>
                    <button
                      onClick={_ => applyPresetWalletActivity()}
                      title="Everything one wallet touched - two selections, account = W OR owner = W"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"Wallet activity (account OR owner)"->React.string}
                    </button>
                    <button
                      onClick={_ => applyPresetAllBlocks()}
                      title="include_all_blocks: true - returns every block in the slot range"
                      className="inline-flex items-center px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 transition-colors"
                    >
                      {"All blocks"->React.string}
                    </button>
                  </div>
                  <div className="mt-2 flex flex-col sm:flex-row sm:items-center gap-1 sm:gap-2">
                    <input
                      type_="text"
                      value={quickStartFeePayer}
                      onChange={e => {
                        let target = ReactEvent.Form.target(e)
                        setQuickStartFeePayer(_ => target["value"])
                      }}
                      ariaLabel="Address for the fee payer and wallet templates"
                      placeholder="Address for the fee payer and wallet templates (optional)"
                      className="min-w-0 sm:flex-1 border border-slate-300 rounded-lg px-3 py-1.5 text-xs focus:outline-none focus:ring-2 focus:ring-slate-500 focus:border-slate-500 transition-colors"
                    />
                    <span className="text-xs text-slate-500">
                      {if String.length(quickStartFeePayer) === 0 {
                        "Uses an example if empty"
                      } else if looksLikePubkey(quickStartFeePayer) {
                        "Looks valid"
                      } else {
                        "Not a valid address"
                      }->React.string}
                    </span>
                  </div>
                </div>
              </div>

              // Section 2: Filters
              <div className="bg-white rounded-xl p-4 sm:p-6 border border-slate-200 shadow-sm">
                <div className="flex items-center mb-4">
                  <div className="flex-1">
                    <h3 className="flex items-center gap-3 text-lg font-semibold text-slate-900">
                      <span
                        className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full border border-slate-300 text-xs font-semibold text-slate-900"
                        ariaLabel="Step 2"
                      >
                        {"2"->React.string}
                      </span>
                      {"Add filters"->React.string}
                    </h3>
                    <p className="mt-1 pl-10 text-sm text-slate-600">
                      {"Define what data you want: "->React.string}
                      <span className="font-medium"> {"instructions"->React.string} </span>
                      {", "->React.string}
                      <span className="font-medium"> {"transactions"->React.string} </span>
                      {", "->React.string}
                      <span className="font-medium"> {"logs"->React.string} </span>
                      {", "->React.string}
                      <span className="font-medium"> {"account activity"->React.string} </span>
                    </p>
                  </div>
                  {totalFilters > 0
                    ? <span
                        className="ml-auto inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-slate-100 text-slate-700"
                      >
                        {`${Int.toString(totalFilters)} filter${totalFilters === 1
                            ? ""
                            : "s"}`->React.string}
                      </span>
                    : React.null}
                </div>

                <div className="mb-6">
                  <div className="flex flex-wrap gap-3">
                    <button
                      onClick={_ => addInstructionFilter()}
                      className="inline-flex items-center px-4 py-2 bg-slate-700 text-white text-sm font-medium rounded-lg transition-colors"
                    >
                      <svg
                        className="w-4 h-4 mr-2"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                        ariaHidden=true
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth="2"
                          d="M12 6v6m0 0v6m0-6h6m-6 0H6"
                        />
                      </svg>
                      {"Instruction filter"->React.string}
                    </button>
                    <button
                      onClick={_ => addTransactionFilter()}
                      className="inline-flex items-center px-4 py-2 bg-slate-700 text-white text-sm font-medium rounded-lg transition-colors"
                    >
                      <svg
                        className="w-4 h-4 mr-2"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                        ariaHidden=true
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth="2"
                          d="M12 6v6m0 0v6m0-6h6m-6 0H6"
                        />
                      </svg>
                      {"Transaction filter"->React.string}
                    </button>
                    <button
                      onClick={_ => addLogFilter()}
                      className="inline-flex items-center px-4 py-2 bg-slate-700 text-white text-sm font-medium rounded-lg transition-colors"
                    >
                      <svg
                        className="w-4 h-4 mr-2"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                        ariaHidden=true
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth="2"
                          d="M12 6v6m0 0v6m0-6h6m-6 0H6"
                        />
                      </svg>
                      {"Log filter"->React.string}
                    </button>
                    <button
                      onClick={_ => addAccountActivityFilter()}
                      className="inline-flex items-center px-4 py-2 bg-slate-700 text-white text-sm font-medium rounded-lg transition-colors"
                    >
                      <svg
                        className="w-4 h-4 mr-2"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                        ariaHidden=true
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth="2"
                          d="M12 6v6m0 0v6m0-6h6m-6 0H6"
                        />
                      </svg>
                      {"Account activity filter"->React.string}
                    </button>
                  </div>
                </div>

                {totalFilters > 0
                  ? <div className="grid gap-4">
                      {query.instructionCalls
                      ->Option.getOr([])
                      ->Array.mapWithIndex((f, i) =>
                        <SolanaInstructionFilter
                          key={`instruction-${Int.toString(i)}`}
                          filterState={f}
                          onFilterChange={updateInstructionFilter(i, _)}
                          onRemove={() => removeInstructionFilter(i)}
                          filterIndex={i}
                          isExpanded={expandedFilterKey === Some(`instruction-${Int.toString(i)}`)}
                          onToggleExpand={() => toggleFilter(`instruction-${Int.toString(i)}`)}
                          selectedTables={currentTables}
                          onIncludeTable={includeTableFields}
                        />
                      )
                      ->React.array}
                      {query.transactions
                      ->Option.getOr([])
                      ->Array.mapWithIndex((f, i) =>
                        <SolanaTransactionFilter
                          key={`transaction-${Int.toString(i)}`}
                          filterState={f}
                          onFilterChange={updateTransactionFilter(i, _)}
                          onRemove={() => removeTransactionFilter(i)}
                          filterIndex={i}
                          isExpanded={expandedFilterKey === Some(`transaction-${Int.toString(i)}`)}
                          onToggleExpand={() => toggleFilter(`transaction-${Int.toString(i)}`)}
                          selectedTables={currentTables}
                          onIncludeTable={includeTableFields}
                        />
                      )
                      ->React.array}
                      {query.logs
                      ->Option.getOr([])
                      ->Array.mapWithIndex((f, i) =>
                        <SolanaLogFilter
                          key={`log-${Int.toString(i)}`}
                          filterState={f}
                          onFilterChange={updateLogFilter(i, _)}
                          onRemove={() => removeLogFilter(i)}
                          filterIndex={i}
                          isExpanded={expandedFilterKey === Some(`log-${Int.toString(i)}`)}
                          onToggleExpand={() => toggleFilter(`log-${Int.toString(i)}`)}
                          selectedTables={currentTables}
                          onIncludeTable={includeTableFields}
                        />
                      )
                      ->React.array}
                      {query.accountActivity
                      ->Option.getOr([])
                      ->Array.mapWithIndex((f, i) =>
                        <SolanaAccountActivityFilter
                          key={`account-activity-${Int.toString(i)}`}
                          filterState={f}
                          onFilterChange={updateAccountActivityFilter(i, _)}
                          onRemove={() => removeAccountActivityFilter(i)}
                          filterIndex={i}
                          isExpanded={expandedFilterKey ===
                            Some(`account-activity-${Int.toString(i)}`)}
                          onToggleExpand={() => toggleFilter(`account-activity-${Int.toString(i)}`)}
                          selectedTables={currentTables}
                          onIncludeTable={includeTableFields}
                        />
                      )
                      ->React.array}
                    </div>
                  : <p className="mt-4 text-xs text-slate-500">
                      {"No filters yet. Add one above, or turn on include_all_blocks to query every block in the slot range."->React.string}
                    </p>}
              </div>

              // Section 3: Field Selection
              <div className="bg-white rounded-xl p-4 sm:p-6 border border-slate-200 shadow-sm">
                <div className="flex items-center mb-4">
                  <div className="flex-1">
                    <h3 className="flex items-center gap-3 text-lg font-semibold text-slate-900">
                      <span
                        className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full border border-slate-300 text-xs font-semibold text-slate-900"
                        ariaLabel="Step 3"
                      >
                        {"3"->React.string}
                      </span>
                      {"Select fields"->React.string}
                    </h3>
                    <p className="mt-1 pl-10 text-sm text-slate-600">
                      {"Choose which fields each table should return. Empty = no rows."->React.string}
                    </p>
                  </div>
                  {totalFields > 0
                    ? <span
                        className="ml-auto inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-slate-100 text-slate-700"
                      >
                        {`${Int.toString(totalFields)} field${totalFields === 1
                            ? ""
                            : "s"}`->React.string}
                      </span>
                    : React.null}
                </div>
                <SolanaFieldSelector
                  fieldSelection={query.fieldSelection}
                  onFieldSelectionChange={updateFieldSelection}
                />
              </div>
            </div>
          </div>
        </div>

        // Right Column - Results
        <div
          className="w-full lg:w-1/2 lg:sticky lg:top-[88px] lg:self-start lg:max-h-[calc(100vh-96px)] lg:overflow-y-auto"
        >
          <div className="py-3 lg:p-4 lg:pl-2">
            <SolanaQueryResults query={query} bearerToken={bearerToken} endpointUrl={endpointUrl} />
          </div>
        </div>
      </div>
    </main>
  </>
}
