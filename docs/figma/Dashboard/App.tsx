import { useState, type ReactNode, type SVGProps } from "react"

type IconName = "grid" | "calendar" | "users" | "package" | "chart" | "wallet" | "settings" | "bell" | "chevron" | "arrow" | "camera" | "download" | "calendarDays" | "more" | "trend" | "info"

const iconPaths: Record<IconName, ReactNode> = {
    grid: (
        <>
            <rect x="3" y="3" width="7" height="7" rx="2" />
            <rect x="14" y="3" width="7" height="7" rx="2" />
            <rect x="3" y="14" width="7" height="7" rx="2" />
            <rect x="14" y="14" width="7" height="7" rx="2" />
        </>
    ),
    calendar: (
        <>
            <rect x="3" y="5" width="18" height="16" rx="3" />
            <path d="M8 3v4M16 3v4M3 10h18" />
        </>
    ),
    users: (
        <>
            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
            <circle cx="9" cy="7" r="4" />
            <path d="M22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75" />
        </>
    ),
    package: (
        <>
            <path d="m21 8-9-5-9 5 9 5 9-5Z" />
            <path d="m3 8 9 5 9-5M3 8v8l9 5 9-5V8M12 13v8" />
        </>
    ),
    chart: (
        <>
            <path d="M3 3v18h18" />
            <path d="m7 16 4-5 4 3 5-7" />
        </>
    ),
    wallet: (
        <>
            <path d="M20 7V5a2 2 0 0 0-2-2H5a3 3 0 0 0 0 6h15v12H5a3 3 0 0 1-3-3V6" />
            <path d="M16 13h2" />
        </>
    ),
    settings: (
        <>
            <circle cx="12" cy="12" r="3" />
            <path d="M19.4 15a1.7 1.7 0 0 0 .34 1.88l.06.06-2.83 2.83-.06-.06A1.7 1.7 0 0 0 15 19.4a1.7 1.7 0 0 0-1 .6 1.7 1.7 0 0 0-.4 1.1V21h-4v-.1A1.7 1.7 0 0 0 8.6 19.4a1.7 1.7 0 0 0-1.88.34l-.06.06-2.83-2.83.06-.06A1.7 1.7 0 0 0 4.6 15a1.7 1.7 0 0 0-.6-1 1.7 1.7 0 0 0-1.1-.4H3v-4h.1A1.7 1.7 0 0 0 4.6 8.6a1.7 1.7 0 0 0-.34-1.88l-.06-.06 2.83-2.83.06.06A1.7 1.7 0 0 0 9 4.6a1.7 1.7 0 0 0 1-.6 1.7 1.7 0 0 0 .4-1.1V3h4v.1A1.7 1.7 0 0 0 15.4 4.6a1.7 1.7 0 0 0 1.88-.34l.06-.06 2.83 2.83-.06.06A1.7 1.7 0 0 0 19.4 9c.37.27.6.64.6 1.1v.1h1v4h-.1A1.7 1.7 0 0 0 19.4 15Z" />
        </>
    ),
    bell: (
        <>
            <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9M14 21h-4" />
        </>
    ),
    chevron: <path d="m9 18 6-6-6-6" />,
    arrow: <path d="m7 17 10-10M7 7h10v10" />,
    camera: (
        <>
            <path d="M14.5 4 16 7h3a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2h3l1.5-3h5Z" />
            <circle cx="12" cy="13" r="4" />
        </>
    ),
    download: (
        <>
            <path d="M12 3v12m0 0 4-4m-4 4-4-4M5 21h14" />
        </>
    ),
    calendarDays: (
        <>
            <rect x="3" y="5" width="18" height="16" rx="3" />
            <path d="M8 3v4M16 3v4M3 10h18M8 14h.01M12 14h.01M16 14h.01M8 18h.01M12 18h.01" />
        </>
    ),
    more: (
        <>
            <circle cx="5" cy="12" r="1" fill="currentColor" stroke="none" />
            <circle cx="12" cy="12" r="1" fill="currentColor" stroke="none" />
            <circle cx="19" cy="12" r="1" fill="currentColor" stroke="none" />
        </>
    ),
    trend: (
        <>
            <path d="m3 17 6-6 4 4 8-8" />
            <path d="M15 7h6v6" />
        </>
    ),
    info: (
        <>
            <circle cx="12" cy="12" r="9" />
            <path d="M12 11v5M12 8h.01" />
        </>
    ),
}

function Icon({
                  name,
                  className = "size-5",
                  ...props
              }: { name: IconName } & SVGProps<SVGSVGElement>) {
    return (
        <svg
            className={className}
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="1.8"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
            {...props}
        >
            {iconPaths[name]}
        </svg>
    )
}

function Card({
                  children,
                  className = "",
              }: {
    children: ReactNode
    className?: string
}) {
    return (
        <section
            className={`rounded-2xl border border-line bg-white shadow-card ${className}`}
        >
            {children}
        </section>
    )
}

const breakdown = [
    { label: "Deposit", amount: "$18,400", percent: 42, color: "bg-ink" },
    {
        label: "Shooting session",
        amount: "$19,840",
        percent: 45,
        color: "bg-sage",
    },
    { label: "Add-ons", amount: "$5,460", percent: 13, color: "bg-mist" },
]

const members = [
    {
        name: "Olivia Martin",
        initials: "OM",
        color: "bg-plum",
        income: "$14,860",
        appointments: 12,
        commission: "$3,418",
        rate: "23%",
    },
    {
        name: "Noah Williams",
        initials: "NW",
        color: "bg-navy",
        income: "$11,420",
        appointments: 9,
        commission: "$2,284",
        rate: "20%",
    },
    {
        name: "Emma Davis",
        initials: "ED",
        color: "bg-rose",
        income: "$9,680",
        appointments: 8,
        commission: "$1,936",
        rate: "20%",
    },
    {
        name: "Liam Miller",
        initials: "LM",
        color: "bg-amber",
        income: "$7,740",
        appointments: 6,
        commission: "$1,548",
        rate: "20%",
    },
]

const chartData = [
    { label: "Oct 1", deposit: 30, balance: 38 },
    { label: "Oct 5", deposit: 45, balance: 58 },
    { label: "Oct 9", deposit: 34, balance: 47 },
    { label: "Oct 13", deposit: 59, balance: 74 },
    { label: "Oct 17", deposit: 48, balance: 62 },
    { label: "Oct 21", deposit: 65, balance: 88 },
    { label: "Oct 25", deposit: 51, balance: 70 },
    { label: "Oct 29", deposit: 72, balance: 96 },
]

function NavItem({
                     icon,
                     label,
                     active = false,
                 }: {
    icon: IconName
    label: string
    active?: boolean
}) {
    return (
        <button
            className={`flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-semibold transition-colors ${
                active
                    ? "bg-ink text-white"
                    : "text-muted hover:bg-canvas hover:text-ink"
            }`}
        >
            <Icon name={icon} className="size-4.5" />
            <span>{label}</span>
        </button>
    )
}

function Change({ value, muted = false }: { value: string; muted?: boolean }) {
    return (
        <span
            className={`inline-flex items-center gap-1 rounded-full px-2 py-1 text-xs font-bold ${
                muted ? "bg-stone text-muted" : "bg-sage-light text-sage-dark"
            }`}
        >
      {!muted && <Icon name="trend" className="size-3" />}
            {value}
    </span>
    )
}

function SplitBar() {
    return (
        <div className="flex h-2.5 w-full overflow-hidden rounded-full bg-stone">
            {breakdown.map((item) => (
                <div
                    key={item.label}
                    className={item.color}
                    style={{ width: `${item.percent}%` }}
                />
            ))}
        </div>
    )
}

function MiniBreakdown({ type }: { type: "personal" | "business" }) {
    const data =
        type === "personal"
            ? [
                ["Deposit", "$3,864"],
                ["Session", "$3,112"],
                ["Add-ons", "$1,710"],
            ]
            : [
                ["Deposit", "$10,950"],
                ["Session", "$12,482"],
                ["Add-ons", "$2,942"],
            ]

    return (
        <div className="mt-5 border-t border-line pt-4">
            <SplitBar />
            <div className="mt-3 grid grid-cols-3 gap-2">
                {data.map(([label, value], index) => (
                    <div key={label}>
                        <div className="flex items-center gap-1.5 text-xs text-muted">
              <span
                  className={`size-1.5 rounded-full ${breakdown[index].color}`}
              />
                            {label}
                        </div>
                        <div className="mt-1 text-sm font-bold text-ink">{value}</div>
                    </div>
                ))}
            </div>
        </div>
    )
}

export default function App() {
    const [timeframe, setTimeframe] = useState("This month")
    const [menuOpen, setMenuOpen] = useState(false)
    const [chartView, setChartView] = useState("Weekly")

    return (
        <div className="min-h-screen bg-canvas font-sans text-ink">
            <aside className="fixed inset-y-0 left-0 z-20 hidden w-sidebar flex-col border-r border-line bg-white p-4 lg:flex">
                <div className="flex h-14 items-center gap-3 px-2">
                    <div className="flex size-9 items-center justify-center rounded-xl bg-ink text-white">
                        <Icon name="camera" className="size-5" />
                    </div>
                    <div>
                        <div className="text-sm font-extrabold tracking-tight">
                            North Studio
                        </div>
                        <div className="text-xs text-muted">Photography</div>
                    </div>
                </div>

                <nav className="mt-7 space-y-1">
                    <NavItem icon="grid" label="Overview" active />
                    <NavItem icon="calendar" label="Appointments" />
                    <NavItem icon="users" label="Members" />
                    <NavItem icon="package" label="Packages" />
                    <NavItem icon="chart" label="Analytics" />
                    <NavItem icon="wallet" label="Payouts" />
                </nav>

                <div className="mt-8 px-3 text-xs font-bold uppercase tracking-widest text-faint">
                    Manage
                </div>
                <nav className="mt-2 space-y-1">
                    <NavItem icon="settings" label="Settings" />
                </nav>

                <div className="mt-auto rounded-2xl bg-canvas p-3">
                    <div className="flex items-center gap-3">
                        <div className="flex size-9 items-center justify-center rounded-full bg-plum text-xs font-bold text-white">
                            AM
                        </div>
                        <div className="min-w-0 flex-1">
                            <div className="truncate text-sm font-bold">Avery Morgan</div>
                            <div className="truncate text-xs text-muted">Studio owner</div>
                        </div>
                        <Icon name="more" className="size-4 text-muted" />
                    </div>
                </div>
            </aside>

            <main className="lg:ml-sidebar">
                <header className="sticky top-0 z-10 flex h-18 items-center justify-between border-b border-line bg-canvas/90 px-5 backdrop-blur-md md:px-8 xl:px-10">
                    <div className="flex items-center gap-3 lg:hidden">
                        <div className="flex size-9 items-center justify-center rounded-xl bg-ink text-white">
                            <Icon name="camera" className="size-5" />
                        </div>
                        <span className="font-extrabold">North Studio</span>
                    </div>
                    <div className="hidden lg:block">
                        <div className="text-xs font-semibold text-muted">
                            Sunday, October 11
                        </div>
                        <div className="text-sm font-bold">Good morning, Avery</div>
                    </div>
                    <div className="flex items-center gap-2">
                        <button
                            className="relative flex size-10 items-center justify-center rounded-xl border border-line bg-white text-muted shadow-card hover:text-ink"
                            aria-label="Notifications"
                        >
                            <Icon name="bell" className="size-4.5" />
                            <span className="absolute right-2.5 top-2.5 size-1.5 rounded-full bg-coral ring-2 ring-white" />
                        </button>
                        <button className="hidden items-center gap-2 rounded-xl border border-line bg-white px-3.5 py-2.5 text-sm font-bold shadow-card sm:flex">
                            <Icon name="download" className="size-4" /> Export
                        </button>
                    </div>
                </header>

                <div className="mx-auto max-w-dashboard px-5 py-7 md:px-8 xl:px-10 xl:py-9">
                    <div className="flex flex-col justify-between gap-5 sm:flex-row sm:items-end">
                        <div>
                            <div className="text-2xl font-extrabold tracking-tight md:text-3xl">
                                Business overview
                            </div>
                            <p className="mt-1 text-sm text-muted">
                                Track revenue, earnings, and your team’s performance.
                            </p>
                        </div>
                        <div className="relative">
                            <button
                                onClick={() => setMenuOpen(!menuOpen)}
                                className="flex w-full items-center gap-3 rounded-xl border border-line bg-white px-3.5 py-2.5 text-left shadow-card sm:w-auto"
                            >
                                <Icon name="calendarDays" className="size-4 text-muted" />
                                <div>
                                    <div className="text-xs font-bold">{timeframe}</div>
                                    <div className="text-xs text-muted">1 Oct – 31 Oct 2026</div>
                                </div>
                                <Icon
                                    name="chevron"
                                    className={`ml-auto size-3.5 transition-transform ${
                                        menuOpen ? "-rotate-90" : "rotate-90"
                                    }`}
                                />
                            </button>
                            {menuOpen && (
                                <div className="absolute right-0 top-full z-30 mt-2 w-56 rounded-xl border border-line bg-white p-1.5 shadow-menu">
                                    {[
                                        "This month",
                                        "Last month",
                                        "Last 30 days",
                                        "This year",
                                        "Custom range",
                                    ].map((item) => (
                                        <button
                                            key={item}
                                            onClick={() => {
                                                setTimeframe(item)
                                                setMenuOpen(false)
                                            }}
                                            className={`w-full rounded-lg px-3 py-2 text-left text-sm font-semibold ${
                                                item === timeframe
                                                    ? "bg-stone text-ink"
                                                    : "text-muted hover:bg-canvas hover:text-ink"
                                            }`}
                                        >
                                            {item}
                                        </button>
                                    ))}
                                </div>
                            )}
                        </div>
                    </div>

                    <div className="mt-6 flex flex-wrap gap-2">
                        <button className="flex items-center gap-2 rounded-full border border-coral/20 bg-coral-light px-3 py-1.5 text-xs font-bold text-coral-dark">
              <span className="flex size-5 items-center justify-center rounded-full bg-coral text-white">
                3
              </span>
                            Unresolved add-ons <Icon name="chevron" className="size-3" />
                        </button>
                        <div className="flex items-center gap-2 rounded-full border border-amber/20 bg-amber-light px-3 py-1.5 text-xs font-bold text-amber-dark">
                            <Icon name="info" className="size-3.5" /> 1 commission above
                            balance
                        </div>
                    </div>

                    <div className="mt-5 grid gap-4 md:grid-cols-2 xl:grid-cols-3">
                        <Card className="p-5 md:p-6">
                            <div className="flex items-start justify-between gap-3">
                                <div className="text-sm font-semibold text-muted">
                                    My earnings
                                </div>
                                <div className="flex size-9 items-center justify-center rounded-xl bg-sage-light text-sage-dark">
                                    <Icon name="wallet" className="size-4.5" />
                                </div>
                            </div>
                            <div className="mt-3 flex items-end gap-3">
                                <div className="text-3xl font-extrabold tracking-tight">
                                    $8,686
                                </div>
                                <Change value="12.4%" />
                            </div>
                            <div className="mt-1 text-xs text-muted">vs 1 Sep – 30 Sep</div>
                            <MiniBreakdown type="personal" />
                        </Card>

                        <Card className="p-5 md:p-6">
                            <div className="flex items-start justify-between gap-3">
                                <div className="text-sm font-semibold text-muted">
                                    Business earnings{" "}
                                    <span className="text-faint">(Owner take)</span>
                                </div>
                                <div className="flex size-9 items-center justify-center rounded-xl bg-lavender text-plum">
                                    <Icon name="chart" className="size-4.5" />
                                </div>
                            </div>
                            <div className="mt-3 flex items-end gap-3">
                                <div className="text-3xl font-extrabold tracking-tight">
                                    $26,374
                                </div>
                                <Change value="8.7%" />
                            </div>
                            <div className="mt-1 text-xs text-muted">vs 1 Sep – 30 Sep</div>
                            <MiniBreakdown type="business" />
                        </Card>

                        <Card className="flex flex-col overflow-hidden md:col-span-2 xl:col-span-1">
                            <div className="flex-1 p-5 md:p-6">
                                <div className="text-sm font-semibold text-muted">
                                    Commission payable
                                </div>
                                <div className="mt-3 flex items-end gap-3">
                                    <div className="text-3xl font-extrabold tracking-tight">
                                        $9,186
                                    </div>
                                    <Change value="6.2%" />
                                </div>
                                <div className="mt-1 text-xs text-muted">vs 1 Sep – 30 Sep</div>
                            </div>
                            <div className="border-t border-line bg-canvas/70 px-5 py-4 md:px-6">
                                <div className="flex items-center justify-between">
                                    <div>
                                        <div className="text-xs font-semibold text-muted">
                                            Next payout
                                        </div>
                                        <div className="mt-0.5 text-sm font-bold">
                                            November 5, 2026
                                        </div>
                                    </div>
                                    <button
                                        className="flex size-9 items-center justify-center rounded-xl bg-white text-ink shadow-card"
                                        aria-label="View payouts"
                                    >
                                        <Icon name="arrow" className="size-4" />
                                    </button>
                                </div>
                            </div>
                        </Card>
                    </div>

                    <div className="mt-4 grid gap-4 xl:grid-cols-12">
                        <Card className="p-5 md:p-6 xl:col-span-5">
                            <div className="flex items-start justify-between">
                                <div>
                                    <div className="text-sm font-semibold text-muted">
                                        Total income
                                    </div>
                                    <div className="mt-2 text-3xl font-extrabold tracking-tight">
                                        $43,700
                                    </div>
                                </div>
                                <Change value="9.3%" />
                            </div>
                            <div className="mt-7">
                                <SplitBar />
                            </div>
                            <div className="mt-6 space-y-4">
                                {breakdown.map((item) => (
                                    <div
                                        key={item.label}
                                        className="flex items-center justify-between"
                                    >
                                        <div className="flex items-center gap-2.5">
                                            <span className={`size-2 rounded-full ${item.color}`} />
                                            <span className="text-sm font-semibold text-muted">
                        {item.label}
                      </span>
                                        </div>
                                        <div className="flex items-center gap-4">
                      <span className="text-xs font-semibold text-faint">
                        {item.percent}%
                      </span>
                                            <span className="w-20 text-right text-sm font-bold">
                        {item.amount}
                      </span>
                                        </div>
                                    </div>
                                ))}
                            </div>
                        </Card>

                        <Card className="p-5 md:p-6 xl:col-span-7">
                            <div className="flex flex-wrap items-start justify-between gap-4">
                                <div>
                                    <div className="text-base font-extrabold">
                                        Income over time
                                    </div>
                                    <div className="mt-1 text-xs text-muted">
                                        Deposit and balance collected this period
                                    </div>
                                </div>
                                <div className="flex rounded-lg bg-stone p-1">
                                    {["Weekly", "Monthly"].map((item) => (
                                        <button
                                            key={item}
                                            onClick={() => setChartView(item)}
                                            className={`rounded-md px-3 py-1.5 text-xs font-bold transition ${
                                                chartView === item
                                                    ? "bg-white text-ink shadow-card"
                                                    : "text-muted"
                                            }`}
                                        >
                                            {item}
                                        </button>
                                    ))}
                                </div>
                            </div>
                            <div className="mt-6 flex items-center gap-5 text-xs font-semibold text-muted">
                <span className="flex items-center gap-2">
                  <span className="size-2 rounded-full bg-ink" />
                  Deposit
                </span>
                                <span className="flex items-center gap-2">
                  <span className="size-2 rounded-full bg-sage" />
                  Balance
                </span>
                            </div>
                            <div className="mt-6 flex h-chart items-end justify-between gap-2 border-b border-line">
                                {chartData.map((bar) => (
                                    <div
                                        key={bar.label}
                                        className="group flex h-full flex-1 flex-col items-center justify-end gap-2"
                                    >
                                        <div className="flex w-full max-w-bar items-end justify-center gap-1">
                                            <div
                                                className="w-2.5 rounded-t-md bg-ink transition-opacity group-hover:opacity-75 sm:w-3.5"
                                                style={{ height: `${bar.deposit}%` }}
                                            />
                                            <div
                                                className="w-2.5 rounded-t-md bg-sage transition-opacity group-hover:opacity-75 sm:w-3.5"
                                                style={{ height: `${bar.balance}%` }}
                                            />
                                        </div>
                                        <span className="pb-2 text-chart text-faint">
                      {bar.label}
                    </span>
                                    </div>
                                ))}
                            </div>
                        </Card>
                    </div>

                    <div className="mt-4 grid gap-4 md:grid-cols-2 xl:grid-cols-4">
                        <Card className="p-5">
                            <div className="flex items-center justify-between">
                                <div className="flex size-9 items-center justify-center rounded-xl bg-lavender text-plum">
                                    <Icon name="package" className="size-4.5" />
                                </div>
                                <Change value="11.2%" />
                            </div>
                            <div className="mt-5 text-sm font-semibold text-muted">
                                Booked revenue
                            </div>
                            <div className="mt-1 text-2xl font-extrabold">$51,320</div>
                        </Card>
                        <Card className="p-5">
                            <div className="flex items-center justify-between">
                                <div className="flex size-9 items-center justify-center rounded-xl bg-sage-light text-sage-dark">
                                    <Icon name="calendar" className="size-4.5" />
                                </div>
                                <Change value="4.8%" />
                            </div>
                            <div className="mt-5 text-sm font-semibold text-muted">
                                Appointments made
                            </div>
                            <div className="mt-1 text-2xl font-extrabold">35</div>
                        </Card>
                        <Card className="p-5 md:col-span-2">
                            <div className="flex h-full items-center justify-between gap-5">
                                <div>
                                    <div className="text-sm font-semibold text-muted">
                                        Average booking value
                                    </div>
                                    <div className="mt-1 text-2xl font-extrabold">$1,466</div>
                                    <div className="mt-2 text-xs text-muted">
                                        Up $128 from last period
                                    </div>
                                </div>
                                <div className="flex h-16 w-28 items-end gap-1">
                                    {[32, 48, 41, 63, 52, 76, 68, 88].map((height, index) => (
                                        <div
                                            key={index}
                                            className={`flex-1 rounded-t-sm ${
                                                index === 7 ? "bg-ink" : "bg-stone-dark"
                                            }`}
                                            style={{ height: `${height}%` }}
                                        />
                                    ))}
                                </div>
                            </div>
                        </Card>
                    </div>

                    <Card className="mt-4 overflow-hidden">
                        <div className="flex items-center justify-between border-b border-line px-5 py-5 md:px-6">
                            <div>
                                <div className="text-base font-extrabold">
                                    Member performance
                                </div>
                                <div className="mt-1 text-xs text-muted">
                                    Income and commissions earned this month
                                </div>
                            </div>
                            <button className="hidden items-center gap-1 text-xs font-bold text-muted hover:text-ink sm:flex">
                                View all <Icon name="chevron" className="size-3" />
                            </button>
                        </div>
                        <div className="overflow-x-auto">
                            <table className="w-full min-w-table text-left">
                                <thead>
                                <tr className="border-b border-line bg-canvas/60 text-xs font-bold uppercase tracking-wide text-faint">
                                    <th className="px-5 py-3.5 md:px-6">Member</th>
                                    <th className="px-5 py-3.5">Income</th>
                                    <th className="px-5 py-3.5">Appointments</th>
                                    <th className="px-5 py-3.5">Commission earned</th>
                                    <th className="px-5 py-3.5 text-right md:px-6">Rate</th>
                                </tr>
                                </thead>
                                <tbody>
                                {members.map((member) => (
                                    <tr
                                        key={member.name}
                                        className="border-b border-line last:border-0 hover:bg-canvas/50"
                                    >
                                        <td className="px-5 py-4 md:px-6">
                                            <div className="flex items-center gap-3">
                                                <div
                                                    className={`flex size-9 items-center justify-center rounded-full ${member.color} text-xs font-bold text-white`}
                                                >
                                                    {member.initials}
                                                </div>
                                                <span className="text-sm font-bold">
                            {member.name}
                          </span>
                                            </div>
                                        </td>
                                        <td className="px-5 py-4 text-sm font-semibold">
                                            {member.income}
                                        </td>
                                        <td className="px-5 py-4 text-sm text-muted">
                                            {member.appointments}
                                        </td>
                                        <td className="px-5 py-4 text-sm font-semibold">
                                            {member.commission}
                                        </td>
                                        <td className="px-5 py-4 text-right md:px-6">
                        <span className="rounded-full bg-stone px-2.5 py-1 text-xs font-bold text-muted">
                          {member.rate}
                        </span>
                                        </td>
                                    </tr>
                                ))}
                                </tbody>
                            </table>
                        </div>
                    </Card>
                </div>
            </main>
        </div>
    )
}
