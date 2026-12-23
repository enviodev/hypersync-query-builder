// envio.dev's top-level nav, so the builder reads as part of the site:
// Products, Solutions, Agents, Resources and Pricing, in the landing's order
// (MarketingNav.res in enviodev/ui). The landing's menus are larger panels;
// here each is a plain list of the same links. Footer.res holds the lists
// both share.

let agents: array<Footer.link> = [
  {label: "Agents overview", href: Footer.site ++ "/agents"},
  {label: "Migrate with AI", href: Footer.docs ++ "/docs/HyperIndex/migrate-with-ai"},
  {label: "Quickstart with AI", href: Footer.docs ++ "/docs/HyperIndex/quickstart-with-ai"},
  {label: "envio-cloud CLI", href: Footer.docs ++ "/docs/HyperIndex/envio-cloud-cli"},
  {label: "Docs MCP server", href: Footer.docs ++ "/docs/HyperIndex/mcp-server"},
  {label: "AGENTS.md", href: Footer.site ++ "/AGENTS.md"},
]

let column = name =>
  Footer.columns
  ->Array.find(((heading, _)) => heading == name)
  ->Option.map(((_, links)) => links)
  ->Option.getOr([])

module Menu = {
  @get external clickCount: ReactEvent.Mouse.t => int = "detail"

  @react.component
  let make = (~label, ~links: array<Footer.link>) => {
    let (isOpen, setIsOpen) = React.useState(() => false)
    let root = Dismiss.use(~isOpen, ~onClose=() => setIsOpen(_ => false))

    <div
      ref={ReactDOM.Ref.domRef(root)}
      className="relative"
      onMouseEnter={_ => setIsOpen(_ => true)}
      onMouseLeave={_ => setIsOpen(_ => false)}
    >
      <button
        type_="button"
        // Hover has already opened the menu for a mouse, so only a key press
        // (click count 0) toggles it.
        onClick={e => {
          let isKeyPress = clickCount(e) === 0
          setIsOpen(prev => isKeyPress ? !prev : true)
        }}
        className="flex h-[38px] items-center gap-1 rounded-md px-3 text-base text-slate-950 transition-colors hover:text-slate-500"
        ariaExpanded=isOpen
      >
        {label->React.string}
        <svg
          className={`h-4 w-4 transition-transform ${isOpen ? "rotate-180" : ""}`}
          fill="none"
          stroke="currentColor"
          viewBox="0 0 24 24"
          ariaHidden=true
        >
          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M19 9l-7 7-7-7" />
        </svg>
      </button>
      // pt-2 keeps the hover bridge between the button and the panel.
      <div
        className={`absolute left-0 top-full z-40 pt-2 transition-opacity duration-150 ${isOpen
            ? "visible opacity-100"
            : "invisible opacity-0"}`}
      >
        <ul className="min-w-[14rem] rounded-lg border border-slate-200 bg-black p-2">
          {links
          ->Array.map(link =>
            <li key=link.href>
              <a
                href=link.href
                className="block rounded-md px-3 py-2 text-sm text-slate-700 transition-colors hover:bg-slate-100 hover:text-slate-950"
              >
                {link.label->React.string}
              </a>
            </li>
          )
          ->React.array}
        </ul>
      </div>
    </div>
  }
}

@react.component
let make = () =>
  <nav ariaLabel="Envio" className="hidden items-center gap-2 lg:flex">
    <Menu label="Products" links={column("Products")} />
    <Menu label="Solutions" links={column("Solutions")} />
    <Menu label="Agents" links=agents />
    <Menu label="Resources" links={column("Resources")} />
    <a
      href={Footer.site ++ "/pricing"}
      className="flex h-[38px] items-center rounded-md px-3 text-base text-slate-950 transition-colors hover:text-slate-500"
    >
      {"Pricing"->React.string}
    </a>
  </nav>

// Below the lg breakpoint the menus and buttons don't fit, so, as on
// envio.dev, a menu button opens a sheet with the same groups.
module MobileMenu = {
  @react.component
  let make = () => {
    let (isOpen, setIsOpen) = React.useState(() => false)
    let root = Dismiss.use(~isOpen, ~onClose=() => setIsOpen(_ => false))
    let groups = [
      ("Products", column("Products")),
      ("Solutions", column("Solutions")),
      ("Agents", agents),
      ("Resources", column("Resources")),
    ]
    <div ref={ReactDOM.Ref.domRef(root)} className="lg:hidden">
      <button
        type_="button"
        onClick={_ => setIsOpen(open_ => !open_)}
        className="flex h-[38px] w-[38px] items-center justify-center rounded-md text-slate-950 transition-colors hover:text-slate-500"
        ariaLabel={isOpen ? "Close menu" : "Open menu"}
        ariaExpanded=isOpen
      >
        <svg
          className="h-6 w-6" fill="none" stroke="currentColor" viewBox="0 0 24 24" ariaHidden=true
        >
          <path
            strokeLinecap="round"
            strokeWidth="2"
            d={isOpen ? "M6 6l12 12M18 6L6 18" : "M4 7h16M4 12h16M4 17h16"}
          />
        </svg>
      </button>
      {isOpen
        ? <div
            className="fixed inset-x-0 bottom-0 top-[88px] z-40 overflow-y-auto overscroll-contain bg-black px-6 pb-14 pt-4"
          >
            <div className="flex flex-col gap-7">
              {groups
              ->Array.map(((heading, links)) =>
                <div key=heading>
                  <p
                    className="mb-2 text-xs font-semibold uppercase tracking-[0.14em] text-slate-500"
                  >
                    {heading->React.string}
                  </p>
                  <ul className="flex flex-col">
                    {links
                    ->Array.map(link =>
                      <li key=link.href>
                        <a
                          href=link.href
                          className="block py-1.5 text-lg text-slate-950 hover:text-slate-500"
                        >
                          {link.label->React.string}
                        </a>
                      </li>
                    )
                    ->React.array}
                  </ul>
                </div>
              )
              ->React.array}
              <a href={Footer.site ++ "/pricing"} className="text-lg text-slate-950">
                {"Pricing"->React.string}
              </a>
              <div className="flex gap-2">
                <a
                  href="https://docs.envio.dev/docs/overview"
                  className="inline-flex h-10 flex-1 items-center justify-center rounded-md border border-slate-300 bg-[#141414] text-sm font-medium text-slate-950"
                >
                  {"Docs"->React.string}
                </a>
                <a
                  href="https://envio.dev/app"
                  className="inline-flex h-10 flex-1 items-center justify-center rounded-md text-sm font-medium envio-cta"
                >
                  {"Sign in"->React.string}
                </a>
              </div>
            </div>
          </div>
        : React.null}
    </div>
  }
}
