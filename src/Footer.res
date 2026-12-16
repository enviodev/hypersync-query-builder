// The envio.dev site footer, so the builder reads as part of envio.dev.
// Columns, labels and URLs mirror FooterSection.res in enviodev/ui. Paths that
// are relative there are absolute here, since this app is on its own domain.

let site = "https://envio.dev"
let docs = "https://docs.envio.dev"
let cdn = "https://d2g39bvrl54zjk.cloudfront.net/envio/socials"

type link = {label: string, href: string}

let columns: array<(string, array<link>)> = [
  (
    "Products",
    [
      {label: "HyperIndex", href: site ++ "/products/hyperindex"},
      {label: "Envio Cloud", href: site ++ "/products/cloud"},
      {label: "HyperSync", href: site ++ "/products/hypersync"},
      {label: "Solana HyperSync", href: site ++ "/products/solana-hypersync"},
      {label: "HyperRPC", href: site ++ "/products/hyperrpc"},
      {label: "Envio APIs", href: site ++ "/apis"},
      {label: "Subgraph Hosting", href: site ++ "/products/subgraph-hosting"},
    ],
  ),
  (
    "Solutions",
    [
      {
        label: "Blockchain APIs & analytics",
        href: site ++ "/solutions/blockchain-apis-and-analytics",
      },
      {label: "Raw chain data", href: site ++ "/solutions/raw-blockchain-data"},
      {label: "Event streaming", href: docs ++ "/docs/HyperIndex/effect-api#sending-webhooks"},
      {label: "AI agents", href: docs ++ "/docs/HyperIndex/quickstart-with-ai"},
      {label: "Subgraph migration", href: docs ++ "/docs/HyperIndex/migration-guide"},
    ],
  ),
  (
    "Pricing",
    [
      {label: "HyperIndex hosting", href: site ++ "/pricing/hosting"},
      {label: "HyperSync", href: site ++ "/pricing/hypersync"},
      {label: "HyperRPC", href: site ++ "/pricing/hyperrpc"},
      {label: "Subgraph Hosting", href: site ++ "/pricing/subgraphs"},
      {label: "Support & services", href: site ++ "/pricing/services"},
    ],
  ),
  (
    "Developers",
    [
      {label: "Quickstart", href: docs ++ "/docs/HyperIndex/quickstart"},
      {label: "Developer docs", href: docs ++ "/docs/overview"},
      {label: "HyperSync docs", href: docs ++ "/docs/HyperSync/overview"},
      {label: "Tutorials", href: site ++ "/blog/tag/tutorials"},
      {
        label: "Examples",
        href: docs ++ "/docs/HyperIndex/example-uniswap-v4-multi-chain-indexer",
      },
      {label: "MCP", href: docs ++ "/docs/HyperIndex/mcp-server"},
      {
        label: "AI skills",
        href: docs ++ "/docs/HyperIndex/quickstart-with-ai#built-for-ai-agents",
      },
      {label: "Request a network", href: site ++ "/request_network"},
    ],
  ),
  (
    "Resources",
    [
      {label: "Case studies", href: site ++ "/blog/tag/case-studies"},
      {label: "Showcase", href: site ++ "/showcase"},
      {label: "Blog", href: site ++ "/blog"},
      {label: "Changelog", href: site ++ "/changelog"},
      {label: "Status", href: site ++ "/status"},
      {label: "Supported chains", href: site ++ "/chains"},
      {label: "Compare alternatives", href: site ++ "/compare"},
      {label: "Brand guidelines", href: site ++ "/brand"},
    ],
  ),
  ("About", [{label: "Careers", href: "https://envio-dev.notion.site"}]),
]

type social = {name: string, href: string, icon: React.element}

let img = (file, alt) =>
  <img src={`${cdn}/${file}`} alt width="24" height="24" className="h-6 w-6" />

let socials: array<social> = [
  {
    name: "GitHub",
    href: "https://github.com/enviodev/hypersync-query-builder",
    icon: img("github-dark.svg", "Envio on GitHub"),
  },
  {name: "X", href: "https://twitter.com/envio_indexer", icon: img("x-dark.svg", "Envio on X")},
  {
    name: "Discord",
    href: "https://discord.gg/envio",
    icon: img("discord-mark-white.svg", "Envio on Discord"),
  },
  {
    name: "Telegram",
    href: "https://t.me/+BeS5ihVUFONjNGFk",
    icon: <svg
      className="h-7 w-7 text-slate-950" viewBox="0 0 24 24" fill="currentColor" ariaHidden=true
    >
      <path
        d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm4.64 6.8c-.15 1.58-.8 5.42-1.13 7.19-.14.75-.42 1-.68 1.03-.58.05-1.02-.38-1.58-.75-.88-.58-1.38-.94-2.23-1.5-.99-.65-.35-1.01.22-1.59.15-.15 2.71-2.48 2.76-2.69.01-.03.01-.14-.05-.2s-.16-.04-.23-.02c-.1.02-1.62 1.03-4.58 3.03-.43.3-.82.44-1.17.43-.39-.01-1.13-.22-1.68-.4-.68-.22-1.22-.34-1.17-.71.02-.2.29-.4.81-.61 3.15-1.37 5.26-2.28 6.32-2.72 3.01-1.25 3.63-1.47 4.04-1.47.09 0 .29.02.42.12.11.08.14.19.15.27-.01.06.01.24 0 .38z"
      />
    </svg>,
  },
  {
    name: "LinkedIn",
    href: "https://www.linkedin.com/company/envio_indexer",
    icon: img("linkedin-dark.svg", "Envio on LinkedIn"),
  },
  {
    name: "YouTube",
    href: "https://www.youtube.com/@envio_indexer",
    icon: img("youtube.svg", "Envio on YouTube"),
  },
]

let linkClass = "text-slate-900 transition-colors hover:text-slate-500"

@react.component
let make = () => {
  let year = Date.make()->Date.getFullYear->Int.toString
  <footer className="mt-auto border-t border-slate-200 bg-black">
    <div
      className="mx-auto grid w-full max-w-7xl grid-cols-2 gap-x-6 gap-y-8 px-6 pt-12 pb-6 font-light leading-8 sm:grid-cols-3 lg:grid-cols-4 xl:flex xl:flex-row xl:items-start xl:justify-between"
    >
      {columns
      ->Array.map(((heading, links)) =>
        <div key=heading className="flex flex-col">
          <h4 className="mb-1 text-base font-bold uppercase text-slate-950">
            {heading->React.string}
          </h4>
          {links
          ->Array.map(l =>
            <a
              key=l.label href=l.href target="_blank" rel="noopener noreferrer" className=linkClass
            >
              {l.label->React.string}
            </a>
          )
          ->React.array}
        </div>
      )
      ->React.array}
      <div className="grid w-fit grid-cols-3 gap-4 self-start">
        {socials
        ->Array.map(s =>
          <a
            key=s.name
            href=s.href
            target="_blank"
            rel="noopener noreferrer"
            ariaLabel={`Envio on ${s.name}`}
            className="flex h-8 w-8 items-center justify-center transition-opacity hover:opacity-70"
          >
            {s.icon}
          </a>
        )
        ->React.array}
      </div>
    </div>
    <div
      className="mx-auto flex max-w-7xl flex-col items-center justify-center gap-x-6 gap-y-3 px-6 pt-4 pb-8 text-sm font-light md:flex-row"
    >
      <p className="text-slate-900"> {`© ${year} Envio. All rights reserved`->React.string} </p>
      <a
        href={docs ++ "/docs/HyperIndex/terms-of-service"}
        target="_blank"
        rel="noopener noreferrer"
        className=linkClass
      >
        {"Terms of service"->React.string}
      </a>
      <a
        href={docs ++ "/docs/HyperIndex/privacy-policy"}
        target="_blank"
        rel="noopener noreferrer"
        className=linkClass
      >
        {"Privacy policy"->React.string}
      </a>
    </div>
  </footer>
}
