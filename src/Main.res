%%raw("import './tailwind.css'")

type ecosystem = Evm | Solana

@val external windowLocation: 'a = "window"
@get external locationOf: 'a => 'b = "location"
@get external hashOf: 'a => string = "hash"
@send external setHash: ('a, string) => unit = "replace"

let getInitialEcosystem = (): ecosystem => {
  let getHash: unit => string = %raw(`() => (typeof window !== 'undefined' ? window.location.hash : '')`)
  let h = getHash()
  if String.includes(h, "solana") {
    Solana
  } else {
    Evm
  }
}

let setHashFor = (e: ecosystem) => {
  let setH: string => unit = %raw(`(s) => { if (typeof window !== 'undefined') window.location.hash = s }`)
  switch e {
  | Solana => setH("solana")
  | Evm => setH("")
  }
}

module AppWrapper = {
  let scrollY = () => %raw(`window.scrollY`)
  @val @scope("window")
  external addScrollListener_: (string, unit => unit) => unit = "addEventListener"
  @val @scope("window")
  external removeScrollListener_: (string, unit => unit) => unit = "removeEventListener"
  let addScrollListener = f => addScrollListener_("scroll", f)
  let removeScrollListener = f => removeScrollListener_("scroll", f)

  let githubPath = "M12 .297c-6.63 0-12 5.373-12 12 0 5.303 3.438 9.8 8.205 11.385.6.113.82-.258.82-.577 0-.285-.01-1.04-.015-2.04-3.338.724-4.042-1.61-4.042-1.61C4.422 18.07 3.633 17.7 3.633 17.7c-1.087-.744.084-.729.084-.729 1.205.084 1.838 1.236 1.838 1.236 1.07 1.835 2.809 1.305 3.495.998.108-.776.417-1.305.76-1.605-2.665-.3-5.466-1.332-5.466-5.93 0-1.31.465-2.38 1.235-3.22-.135-.303-.54-1.523.105-3.176 0 0 1.005-.322 3.3 1.23.96-.267 1.98-.399 3-.405 1.02.006 2.04.138 3 .405 2.28-1.552 3.285-1.23 3.285-1.23.645 1.653.24 2.873.12 3.176.765.84 1.23 1.91 1.23 3.22 0 4.61-2.805 5.625-5.475 5.92.42.36.81 1.096.81 2.22 0 1.606-.015 2.896-.015 3.286 0 .315.21.69.825.57C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12-12"

  // HyperIndex's GitHub stars, as the landing's nav shows them. None if the
  // request fails or is rate limited.
  let fetchStars: unit => promise<option<int>> = %raw(`async function () {
  try {
    const r = await fetch("https://api.github.com/repos/enviodev/hyperindex");
    if (!r.ok) return undefined;
    const j = await r.json();
    return typeof j.stargazers_count === "number" ? j.stargazers_count : undefined;
  } catch (_) { return undefined; }
}`)

  @react.component
  let make = () => {
    let (bearerToken, setBearerToken) = React.useState(() => AuthToken.getToken())
    let (ecosystem, setEcosystem) = React.useState(getInitialEcosystem)

    let handleTokenUpdate = (token: string) => {
      if AuthToken.saveToken(token) {
        setBearerToken(_ => Some(token))
      }
    }

    let handleTokenClear = () => {
      if AuthToken.clearToken() {
        setBearerToken(_ => None)
      }
    }

    let switchEcosystem = (e: ecosystem) => {
      setEcosystem(_ => e)
      setHashFor(e)
    }

    let (heroTitle, heroDescription, docsUrl) = switch ecosystem {
    | Evm => (
        "HyperSync Query Builder",
        "Build a HyperSync query by picking a chain, filters and fields. Run it here, or copy it as JSON or cURL for your own code.",
        "https://docs.envio.dev/docs/HyperSync/overview",
      )
    | Solana => (
        "HyperSync Query Builder for Solana",
        "Build a Solana HyperSync query by picking instructions, transactions, logs and fields. Run it here, or copy it as JSON or cURL for your own code.",
        "https://docs.envio.dev/docs/HyperSync/solana",
      )
    }

    let (hasScrolled, setHasScrolled) = React.useState(() => false)
    let (stars, setStars) = React.useState(() => None)
    React.useEffect0(() => {
      fetchStars()
      ->Promise.then(count => {
        setStars(_ => count)
        Promise.resolve()
      })
      ->ignore
      None
    })
    React.useEffect0(() => {
      let onScroll = () => setHasScrolled(_ => scrollY() > 8)
      onScroll()
      addScrollListener(onScroll)
      Some(() => removeScrollListener(onScroll))
    })

    <div className="min-h-screen bg-slate-50 flex flex-col">
      <div className="fixed inset-x-0 top-0 z-20 h-6 bg-black" ariaHidden=true />
      // Matches envio.dev's nav: a black bar in a centred max-w-7xl container,
      // 24px from the top, that gains a border once the page scrolls.
      <header className="sticky top-6 z-30 mt-6 mx-auto w-full max-w-7xl">
        <div
          className={`mx-3 rounded-lg border bg-black py-2 pl-4 pr-2 transition-all duration-300 ${hasScrolled
              ? "border-slate-200"
              : "border-black"}`}
        >
          <div className="flex items-center justify-between">
            <div className="flex items-center space-x-4">
              <a
                href="https://envio.dev"
                target="_blank"
                rel="noopener noreferrer"
                className="flex items-center"
              >
                <span className="envio-logo block text-4xl font-bold uppercase leading-none">
                  {"Envio"->React.string}
                </span>
              </a>
            </div>
            <SiteNav.MobileMenu />
            <div className="hidden items-center gap-6 lg:flex">
              <SiteNav />
              <div className="flex items-center gap-2">
                <a
                  href="https://github.com/enviodev/hyperindex"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="group flex h-[38px] min-w-[38px] items-center justify-center gap-2 px-3 text-slate-950 transition-colors hover:text-slate-500"
                  ariaLabel="HyperIndex on GitHub"
                >
                  <svg className="h-5 w-5" fill="currentColor" viewBox="0 0 24 24" ariaHidden=true>
                    <path d=githubPath />
                  </svg>
                  {switch stars {
                  | Some(count) =>
                    <span className="flex items-center gap-1 text-base">
                      {count->Int.toString->React.string}
                      <svg
                        className="h-4 w-4"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="1.5"
                        viewBox="0 0 24 24"
                        ariaHidden=true
                      >
                        <path
                          strokeLinejoin="round"
                          d="M12 3.5l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.9l-5.2 2.7 1-5.8-4.3-4.1 5.9-.9L12 3.5z"
                        />
                      </svg>
                    </span>
                  | None => React.null
                  }}
                </a>
                <a
                  href="https://docs.envio.dev/docs/overview"
                  className="inline-flex h-[38px] shrink-0 items-center gap-2 whitespace-nowrap rounded-md border border-slate-300 bg-[#141414] px-4 text-sm font-medium text-slate-950 transition-colors duration-150 hover:border-slate-950"
                >
                  <svg
                    className="h-4 w-4"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="1.75"
                    viewBox="0 0 24 24"
                    ariaHidden=true
                  >
                    <path
                      strokeLinecap="round"
                      strokeLinejoin="round"
                      d="M12 6.5C10.5 5.3 8.2 4.75 5 4.75v13c3.2 0 5.5.55 7 1.75m0-13c1.5-1.2 3.8-1.75 7-1.75v13c-3.2 0-5.5.55-7 1.75m0-13v13"
                    />
                  </svg>
                  {"Docs"->React.string}
                </a>
                <a
                  href="https://envio.dev/app"
                  className="inline-flex h-[38px] shrink-0 items-center whitespace-nowrap rounded-md px-4 text-sm font-medium transition-colors envio-cta"
                >
                  {"Sign in"->React.string}
                </a>
              </div>
            </div>
          </div>
        </div>
      </header>
      // z-10 lets the token panel open over the builder below. Only the scene
      // is clipped to the hero.
      <section className="relative z-10 px-6 pt-10 pb-8 text-center">
        <div className="pointer-events-none absolute inset-0 overflow-hidden">
          <HeroScene resetKey={heroTitle} />
        </div>
        <nav ariaLabel="Breadcrumb" className="relative mx-auto w-fit text-sm text-slate-500">
          <a href="https://envio.dev" className="transition-colors hover:text-slate-900">
            {"Home"->React.string}
          </a>
          <span className="mx-2" ariaHidden=true> {"/"->React.string} </span>
          <a
            href="https://envio.dev/products/hypersync"
            className="transition-colors hover:text-slate-900"
          >
            {"HyperSync"->React.string}
          </a>
          <span className="mx-2" ariaHidden=true> {"/"->React.string} </span>
          <span className="text-slate-900" ariaCurrent=#page>
            {"Query Builder"->React.string}
          </span>
        </nav>
        <h1
          className="hero-shimmer relative mx-auto mt-4 w-fit max-w-5xl text-4xl font-bold leading-[1.08] tracking-tight [text-wrap:balance] sm:text-5xl lg:text-6xl"
        >
          {heroTitle->React.string}
        </h1>
        <p className="relative mx-auto mt-4 max-w-2xl text-lg text-slate-500">
          {heroDescription->React.string}
        </p>
        <div className="relative mt-6 flex flex-col items-center justify-center gap-3 sm:flex-row">
          <TokenSettings
            token={bearerToken}
            onTokenUpdate={handleTokenUpdate}
            onTokenClear={handleTokenClear}
            className="inline-flex h-10 items-center gap-2 rounded-md px-5 text-sm font-medium envio-gradient-button"
          />
          <a
            href=docsUrl
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex h-10 items-center gap-2 rounded-md border border-slate-300 bg-[#141414] px-5 text-sm font-medium text-slate-950 transition-colors duration-150 hover:border-slate-950"
          >
            {"Read the docs"->React.string}
          </a>
        </div>
      </section>
      <div className="flex justify-center px-6">
        <div
          role="group"
          ariaLabel="Ecosystem"
          className="inline-flex h-[38px] items-center rounded-md border border-slate-300 bg-slate-50 p-1"
        >
          <button
            type_="button"
            onClick={_ => switchEcosystem(Evm)}
            ariaPressed={ecosystem === Evm ? #"true" : #"false"}
            className={`h-full px-3 text-sm font-medium rounded transition-colors ${ecosystem ===
                Evm
                ? "bg-slate-200 text-slate-950"
                : "text-slate-600 hover:text-slate-900"}`}
          >
            {"EVM"->React.string}
          </button>
          <button
            type_="button"
            onClick={_ => switchEcosystem(Solana)}
            ariaPressed={ecosystem === Solana ? #"true" : #"false"}
            className={`h-full px-3 text-sm font-medium rounded transition-colors ${ecosystem ===
                Solana
                ? "bg-slate-200 text-slate-950"
                : "text-slate-600 hover:text-slate-900"}`}
          >
            {"Solana"->React.string}
          </button>
        </div>
      </div>
      {switch ecosystem {
      | Evm => <App bearerToken onTokenSubmit={handleTokenUpdate} />
      | Solana => <SolanaApp bearerToken onTokenSubmit={handleTokenUpdate} />
      }}
      <Footer />
    </div>
  }
}

ReactDOM.querySelector("#root")
->Belt.Option.getExn
->ReactDOM.Client.createRoot
->ReactDOM.Client.Root.render(
  <React.StrictMode>
    <AppWrapper />
  </React.StrictMode>,
)
