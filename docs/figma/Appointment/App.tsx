import { useState, useRef, useEffect } from "react";
import {
    Check,
    Copy,
    Pencil,
    X,
    Save,
    Percent,
    Euro,
    ChevronRight,
    Plus,
    ChevronLeft,
    Users2,
    Camera,
    Heart,
    User,
    Mail,
    Send,
    Trash2,
} from "lucide-react";

// ─── Types ───────────────────────────────────────────────────────────────────

interface Price {
    amount: string;
    currency: string;
    from: string;
    to: string | null;
    isCurrent: boolean;
}

interface Package {
    id: string;
    name: string;
    description: string;
    duration: string;
    photos: number;
    jotformAlias: string;
    prices: Price[];
}

interface Category {
    id: string;
    name: string;
    icon: string;
    packages: Package[];
}

interface Commission {
    packageId: string;
    packageName: string;
    categoryName: string;
    value: string;
    type: "%" | "EUR";
}

interface Member {
    id: string;
    name: string;
    role: string;
    email: string;
    commissions: Commission[];
}

interface Addon {
    id: number;
    name: string;
    jotformAlias: string;
    isActive: boolean;
    hasDuration: boolean;
    hasQuantity: boolean;
    durationMinutes: number | null;
    price: string; // amount in EUR, no symbol
}

interface AppointmentAddon {
    addonId: number;
    quantity: number;
}

// ─── Addons data ──────────────────────────────────────────────────────────────

const initialAddons: Addon[] = [
    { id: 1,  name: "Reel Video",       jotformAlias: "Reel Video – €30 (15–60 Seconds Portrait Orientation, Simple Social Media Video.)", isActive: true,  hasDuration: false, hasQuantity: false, durationMinutes: null, price: "30"  },
    { id: 2,  name: "Extra Location",   jotformAlias: "extra_location",  isActive: true,  hasDuration: true,  hasQuantity: true,  durationMinutes: 60,   price: "50"  },
    { id: 3,  name: "Rush Delivery",    jotformAlias: "rush_delivery",   isActive: true,  hasDuration: false, hasQuantity: false, durationMinutes: null, price: "40"  },
    { id: 4,  name: "Extra Hour",       jotformAlias: "extra_hour",      isActive: true,  hasDuration: true,  hasQuantity: true,  durationMinutes: 60,   price: "80"  },
    { id: 5,  name: "Photo Album",      jotformAlias: "photo_album",     isActive: true,  hasDuration: false, hasQuantity: false, durationMinutes: null, price: "120" },
    { id: 6,  name: "Drone Footage",    jotformAlias: "drone_footage",   isActive: true,  hasDuration: false, hasQuantity: false, durationMinutes: null, price: "150" },
    { id: 7,  name: "Printed Portraits",jotformAlias: "printed_portraits",isActive: true, hasDuration: false, hasQuantity: true,  durationMinutes: null, price: "25"  },
    { id: 8,  name: "Second Photographer", jotformAlias: "second_photographer", isActive: true, hasDuration: false, hasQuantity: false, durationMinutes: null, price: "200" },
];

// ─── Pricing data ─────────────────────────────────────────────────────────────

const initialPricingData: Category[] = [
    {
        id: "tourist",
        name: "Tourist",
        icon: "◎",
        packages: [
            {
                id: "tourist-a",
                name: "Package A",
                description: "City walk session, 1 location",
                duration: "1 hour",
                photos: 20,
                jotformAlias: "tourist_a",
                prices: [
                    {
                        amount: "120",
                        currency: "EUR",
                        from: "01/2024",
                        to: "12/2024",
                        isCurrent: false,
                    },
                    {
                        amount: "140",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "160",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
            {
                id: "tourist-b",
                name: "Package B",
                description: "2 locations, relaxed pace",
                duration: "2 hours",
                photos: 40,
                jotformAlias: "tourist_b",
                prices: [
                    {
                        amount: "200",
                        currency: "EUR",
                        from: "01/2024",
                        to: "12/2024",
                        isCurrent: false,
                    },
                    {
                        amount: "230",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "260",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
            {
                id: "tourist-c",
                name: "Package C",
                description: "Half-day, 4 locations",
                duration: "4 hours",
                photos: 80,
                jotformAlias: "tourist_c",
                prices: [
                    {
                        amount: "350",
                        currency: "EUR",
                        from: "06/2024",
                        to: "12/2024",
                        isCurrent: false,
                    },
                    {
                        amount: "390",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "420",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
        ],
    },
    {
        id: "wedding",
        name: "Wedding",
        icon: "◇",
        packages: [
            {
                id: "wedding-a",
                name: "Package A",
                description: "Ceremony only",
                duration: "3 hours",
                photos: 100,
                jotformAlias: "wedding_a",
                prices: [
                    {
                        amount: "800",
                        currency: "EUR",
                        from: "01/2023",
                        to: "12/2023",
                        isCurrent: false,
                    },
                    {
                        amount: "950",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "1 050",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
            {
                id: "wedding-b",
                name: "Package B",
                description: "Full day coverage",
                duration: "8 hours",
                photos: 300,
                jotformAlias: "wedding_b",
                prices: [
                    {
                        amount: "1 500",
                        currency: "EUR",
                        from: "01/2023",
                        to: "12/2023",
                        isCurrent: false,
                    },
                    {
                        amount: "1 900",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "2 100",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
            {
                id: "wedding-c",
                name: "Package C",
                description: "Two-day + album",
                duration: "2 days",
                photos: 500,
                jotformAlias: "wedding_c",
                prices: [
                    {
                        amount: "2 800",
                        currency: "EUR",
                        from: "01/2024",
                        to: "12/2024",
                        isCurrent: false,
                    },
                    {
                        amount: "3 200",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "3 600",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
            {
                id: "wedding-d",
                name: "Package D",
                description: "Destination, travel included",
                duration: "2 days",
                photos: 600,
                jotformAlias: "wedding_d",
                prices: [
                    {
                        amount: "4 500",
                        currency: "EUR",
                        from: "03/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "5 000",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
        ],
    },
    {
        id: "business",
        name: "Business",
        icon: "▣",
        packages: [
            {
                id: "business-a",
                name: "Package A",
                description: "Single headshot session",
                duration: "1 hour",
                photos: 10,
                jotformAlias: "business_a",
                prices: [
                    {
                        amount: "150",
                        currency: "EUR",
                        from: "01/2024",
                        to: "12/2024",
                        isCurrent: false,
                    },
                    {
                        amount: "170",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "190",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
            {
                id: "business-b",
                name: "Package B",
                description: "Team headshots, up to 5 people",
                duration: "2 hours",
                photos: 30,
                jotformAlias: "business_b",
                prices: [
                    {
                        amount: "400",
                        currency: "EUR",
                        from: "01/2024",
                        to: "12/2024",
                        isCurrent: false,
                    },
                    {
                        amount: "450",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "500",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
            {
                id: "business-c",
                name: "Package C",
                description: "Office & brand story",
                duration: "4 hours",
                photos: 60,
                jotformAlias: "business_c",
                prices: [
                    {
                        amount: "700",
                        currency: "EUR",
                        from: "06/2024",
                        to: "12/2024",
                        isCurrent: false,
                    },
                    {
                        amount: "800",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "900",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
            {
                id: "business-d",
                name: "Package D",
                description: "Full brand day",
                duration: "8 hours",
                photos: 120,
                jotformAlias: "business_d",
                prices: [
                    {
                        amount: "1 200",
                        currency: "EUR",
                        from: "01/2025",
                        to: "12/2025",
                        isCurrent: false,
                    },
                    {
                        amount: "1 400",
                        currency: "EUR",
                        from: "01/2026",
                        to: null,
                        isCurrent: true,
                    },
                ],
            },
        ],
    },
];

// ─── Members data ─────────────────────────────────────────────────────────────

const allPackages = initialPricingData.flatMap((cat) =>
    cat.packages.map((pkg) => ({
        ...pkg,
        categoryName: cat.name,
    })),
);

const initialMembers: Member[] = [
    {
        id: "m1",
        name: "Sophie Martin",
        role: "Senior Photographer",
        email: "sophie.martin@studio.com",
        commissions: [
            {
                packageId: "tourist-a",
                packageName: "Package A",
                categoryName: "Tourist",
                value: "10",
                type: "%",
            },
            {
                packageId: "tourist-b",
                packageName: "Package B",
                categoryName: "Tourist",
                value: "10",
                type: "%",
            },
            {
                packageId: "wedding-a",
                packageName: "Package A",
                categoryName: "Wedding",
                value: "150",
                type: "EUR",
            },
            {
                packageId: "wedding-b",
                packageName: "Package B",
                categoryName: "Wedding",
                value: "200",
                type: "EUR",
            },
            {
                packageId: "business-a",
                packageName: "Package A",
                categoryName: "Business",
                value: "8",
                type: "%",
            },
        ],
    },
    {
        id: "m2",
        name: "Lucas Fontaine",
        role: "Photographer",
        email: "lucas.fontaine@studio.com",
        commissions: [
            {
                packageId: "tourist-a",
                packageName: "Package A",
                categoryName: "Tourist",
                value: "8",
                type: "%",
            },
            {
                packageId: "tourist-c",
                packageName: "Package C",
                categoryName: "Tourist",
                value: "8",
                type: "%",
            },
            {
                packageId: "wedding-c",
                packageName: "Package C",
                categoryName: "Wedding",
                value: "12",
                type: "%",
            },
            {
                packageId: "business-b",
                packageName: "Package B",
                categoryName: "Business",
                value: "50",
                type: "EUR",
            },
        ],
    },
    {
        id: "m3",
        name: "Amélie Dubois",
        role: "Junior Photographer",
        email: "amelie.dubois@studio.com",
        commissions: [
            {
                packageId: "tourist-a",
                packageName: "Package A",
                categoryName: "Tourist",
                value: "5",
                type: "%",
            },
            {
                packageId: "tourist-b",
                packageName: "Package B",
                categoryName: "Tourist",
                value: "5",
                type: "%",
            },
            {
                packageId: "business-a",
                packageName: "Package A",
                categoryName: "Business",
                value: "5",
                type: "%",
            },
        ],
    },
    {
        id: "m4",
        name: "Marc Leblanc",
        role: "Sales Manager",
        email: "marc.leblanc@studio.com",
        commissions: [
            {
                packageId: "wedding-a",
                packageName: "Package A",
                categoryName: "Wedding",
                value: "80",
                type: "EUR",
            },
            {
                packageId: "wedding-b",
                packageName: "Package B",
                categoryName: "Wedding",
                value: "120",
                type: "EUR",
            },
            {
                packageId: "wedding-d",
                packageName: "Package D",
                categoryName: "Wedding",
                value: "180",
                type: "EUR",
            },
            {
                packageId: "business-c",
                packageName: "Package C",
                categoryName: "Business",
                value: "6",
                type: "%",
            },
            {
                packageId: "business-d",
                packageName: "Package D",
                categoryName: "Business",
                value: "6",
                type: "%",
            },
        ],
    },
];

// ─── Shared mono style ────────────────────────────────────────────────────────

const mono = { fontFamily: "'JetBrains Mono', monospace" };

// ─── Palette panel ────────────────────────────────────────────────────────────

const paletteGroups = [
    {
        group: "Backgrounds",
        tokens: [
            {
                name: "Main BG",
                token: "--background",
                value: "#e4e4e7",
            },
            {
                name: "Sidebar BG",
                token: "--secondary / --muted",
                value: "#f4f4f5",
            },
            {
                name: "Active / Card",
                token: "--card",
                value: "#ffffff",
            },
        ],
    },
    {
        group: "Text",
        tokens: [
            {
                name: "Primary Text",
                token: "--foreground",
                value: "#18181b",
            },
            {
                name: "Muted Text",
                token: "--muted-foreground",
                value: "#71717a",
            },
        ],
    },
    {
        group: "Interactive",
        tokens: [
            { name: "Primary", token: "--primary", value: "#18181b" },
            {
                name: "Primary foreground",
                token: "--primary-foreground",
                value: "#ffffff",
            },
        ],
    },
    {
        group: "Structural",
        tokens: [
            { name: "Border", token: "--border", value: "#d4d4d8" },
        ],
    },
];

function Palette() {
    const [copied, setCopied] = useState<string | null>(null);

    function copy(value: string, key: string) {
        navigator.clipboard.writeText(value);
        setCopied(key);
        setTimeout(() => setCopied(null), 1500);
    }

    return (
        <div className="w-full mt-14">
            <div className="mb-6">
                <p
                    className="text-xs tracking-[0.2em] uppercase text-muted-foreground mb-1"
                    style={mono}
                >
                    Design Tokens
                </p>
                <h2 className="text-xl font-semibold text-foreground tracking-tight">
                    Color Palette
                </h2>
                <p className="text-sm text-muted-foreground mt-1">
                    Click any swatch to copy the hex value.
                </p>
            </div>
            <div className="grid grid-cols-2 gap-5">
                {paletteGroups.map((group) => (
                    <div
                        key={group.group}
                        className="border border-border rounded-xl overflow-hidden bg-card"
                    >
                        <div className="px-5 py-3 border-b border-border">
              <span
                  className="text-[10px] tracking-[0.18em] uppercase text-muted-foreground"
                  style={mono}
              >
                {group.group}
              </span>
                        </div>
                        <div className="divide-y divide-border">
                            {group.tokens.map((t) => (
                                <button
                                    key={t.token}
                                    onClick={() => copy(t.value, t.token)}
                                    className="w-full flex items-center gap-4 px-5 py-3 hover:bg-secondary transition-colors group"
                                >
                  <span
                      className="w-8 h-8 rounded-md shrink-0 border border-black/10"
                      style={{ background: t.value }}
                  />
                                    <div className="text-left flex-1 min-w-0">
                                        <p className="text-sm font-medium text-foreground leading-none mb-1">
                                            {t.name}
                                        </p>
                                        <p
                                            className="text-[11px] text-muted-foreground"
                                            style={mono}
                                        >
                                            {t.token}
                                        </p>
                                    </div>
                                    <div className="flex items-center gap-2 shrink-0">
                    <span
                        className="text-[11px] text-muted-foreground"
                        style={mono}
                    >
                      {t.value}
                    </span>
                                        {copied === t.token ? (
                                            <Check
                                                size={13}
                                                className="text-foreground"
                                            />
                                        ) : (
                                            <Copy
                                                size={13}
                                                className="text-muted-foreground opacity-0 group-hover:opacity-100 transition-opacity"
                                            />
                                        )}
                                    </div>
                                </button>
                            ))}
                        </div>
                    </div>
                ))}
            </div>
            <div className="mt-5 border border-border rounded-xl bg-card overflow-hidden">
                <div className="px-5 py-3 border-b border-border">
          <span
              className="text-[10px] tracking-[0.18em] uppercase text-muted-foreground"
              style={mono}
          >
            Typography
          </span>
                </div>
                <div className="px-5 py-4 flex flex-col gap-3">
                    <div className="flex items-baseline justify-between">
            <span
                className="text-2xl font-semibold text-foreground"
                style={{ fontFamily: "'Inter', sans-serif" }}
            >
              Inter — headings & UI
            </span>
                        <span
                            className="text-xs text-muted-foreground"
                            style={mono}
                        >
              font-weight 400 600
            </span>
                    </div>
                    <div className="flex items-baseline justify-between border-t border-border pt-3">
            <span
                className="text-base text-foreground"
                style={mono}
            >
              JetBrains Mono — prices, labels, tokens
            </span>
                        <span
                            className="text-xs text-muted-foreground"
                            style={mono}
                        >
              font-weight 400
            </span>
                    </div>
                </div>
            </div>
        </div>
    );
}

// ─── Shared inline field ──────────────────────────────────────────────────────

function Field({
                   label,
                   value,
                   onChange,
                   placeholder,
                   type = "text",
                   autoFocus = false,
               }: {
    label: string;
    value: string;
    onChange: (v: string) => void;
    placeholder?: string;
    type?: string;
    autoFocus?: boolean;
}) {
    const ref = useRef<HTMLInputElement>(null);
    useEffect(() => {
        if (autoFocus) ref.current?.focus();
    }, [autoFocus]);
    return (
        <div className="flex flex-col gap-1">
            <label
                className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground"
                style={mono}
            >
                {label}
            </label>
            <input
                ref={ref}
                type={type}
                value={value}
                onChange={(e) => onChange(e.target.value)}
                placeholder={placeholder}
                className="w-full text-sm px-3 py-2 rounded-lg border border-border bg-background text-foreground outline-none focus:border-primary transition-colors placeholder:text-muted-foreground/50"
                style={mono}
            />
        </div>
    );
}

// ─── Page 1 — Pricing ─────────────────────────────────────────────────────────

const CATEGORY_ICONS = ["◎", "◇", "▣", "◈", "◉", "◆", "▲", "●"];

function PricingPage() {
    const [categories, setCategories] = useState<Category[]>(
        initialPricingData,
    );
    const [selectedCategoryId, setSelectedCategoryId] = useState(
        initialPricingData[0].id,
    );
    const [selectedPackageId, setSelectedPackageId] = useState(
        initialPricingData[0].packages[0].id,
    );

    // creation states
    const [addingCategory, setAddingCategory] = useState(false);
    const [newCatName, setNewCatName] = useState("");

    const [addingPackage, setAddingPackage] = useState(false);
    const [newPkgName, setNewPkgName] = useState("");
    const [newPkgDuration, setNewPkgDuration] = useState("");
    const [newPkgPhotos, setNewPkgPhotos] = useState("");

    const [addingPrice, setAddingPrice] = useState(false);
    const [newPriceFrom, setNewPriceFrom] = useState("");
    const [newPriceAmount, setNewPriceAmount] = useState("");

    // package edit state
    const [editingPackageId, setEditingPackageId] = useState<
        string | null
    >(null);
    const [pkgEditDraft, setPkgEditDraft] = useState<{
        name: string;
        description: string;
        jotformAlias: string;
    } | null>(null);

    const selectedCategory =
        categories.find((c) => c.id === selectedCategoryId) ??
        categories[0];
    const selectedPackage =
        selectedCategory.packages.find(
            (p) => p.id === selectedPackageId,
        ) ?? selectedCategory.packages[0];

    function selectCategory(catId: string) {
        setSelectedCategoryId(catId);
        const cat = categories.find((c) => c.id === catId)!;
        setSelectedPackageId(cat.packages[0]?.id ?? "");
        setAddingPackage(false);
        setAddingPrice(false);
        setEditingPackageId(null);
        setPkgEditDraft(null);
    }

    function submitCategory() {
        if (!newCatName.trim()) return;
        const id =
            newCatName.trim().toLowerCase().replace(/\s+/g, "-") +
            "-" +
            Date.now();
        const icon =
            CATEGORY_ICONS[categories.length % CATEGORY_ICONS.length];
        const newCat: Category = {
            id,
            name: newCatName.trim(),
            icon,
            packages: [],
        };
        setCategories((prev) => [...prev, newCat]);
        setSelectedCategoryId(id);
        setSelectedPackageId("");
        setNewCatName("");
        setAddingCategory(false);
    }

    function submitPackage() {
        if (!newPkgName.trim()) return;
        const id =
            selectedCategoryId +
            "-" +
            newPkgName.trim().toLowerCase().replace(/\s+/g, "-") +
            "-" +
            Date.now();
        const newPkg: Package = {
            id,
            name: newPkgName.trim(),
            description: "",
            duration: newPkgDuration.trim() || "—",
            photos: parseInt(newPkgPhotos) || 0,
            jotformAlias: "",
            prices: [],
        };
        setCategories((prev) =>
            prev.map((c) =>
                c.id === selectedCategoryId
                    ? { ...c, packages: [...c.packages, newPkg] }
                    : c,
            ),
        );
        setSelectedPackageId(id);
        setNewPkgName("");
        setNewPkgDuration("");
        setNewPkgPhotos("");
        setAddingPackage(false);
        setAddingPrice(false);
        // open edit form so user can fill description + jotform alias
        setEditingPackageId(id);
        setPkgEditDraft({
            name: newPkgName.trim(),
            description: "",
            jotformAlias: "",
        });
    }

    function startEditPackage(pkg: Package) {
        setEditingPackageId(pkg.id);
        setPkgEditDraft({
            name: pkg.name,
            description: pkg.description,
            jotformAlias: pkg.jotformAlias,
        });
        setAddingPackage(false);
        setAddingPrice(false);
    }

    function savePackage() {
        if (!pkgEditDraft || !editingPackageId) return;
        setCategories((prev) =>
            prev.map((c) =>
                c.id !== selectedCategoryId
                    ? c
                    : {
                        ...c,
                        packages: c.packages.map((p) =>
                            p.id !== editingPackageId
                                ? p
                                : {
                                    ...p,
                                    name: pkgEditDraft.name.trim() || p.name,
                                    description:
                                        pkgEditDraft.description.trim(),
                                    jotformAlias:
                                        pkgEditDraft.jotformAlias.trim(),
                                },
                        ),
                    },
            ),
        );
        setEditingPackageId(null);
        setPkgEditDraft(null);
    }

    function deletePackage(pkgId: string) {
        setCategories((prev) =>
            prev.map((c) =>
                c.id !== selectedCategoryId
                    ? c
                    : {
                        ...c,
                        packages: c.packages.filter(
                            (p) => p.id !== pkgId,
                        ),
                    },
            ),
        );
        const remaining = selectedCategory.packages.filter(
            (p) => p.id !== pkgId,
        );
        setSelectedPackageId(remaining[0]?.id ?? "");
        setEditingPackageId(null);
        setPkgEditDraft(null);
        setAddingPrice(false);
    }

    function submitPrice() {
        if (!newPriceFrom.trim() || !newPriceAmount.trim()) return;
        setCategories((prev) =>
            prev.map((c) =>
                c.id !== selectedCategoryId
                    ? c
                    : {
                        ...c,
                        packages: c.packages.map((p) =>
                            p.id !== selectedPackage.id
                                ? p
                                : {
                                    ...p,
                                    prices: [
                                        ...p.prices.map((pr) =>
                                            pr.isCurrent
                                                ? {
                                                    ...pr,
                                                    isCurrent: false,
                                                    to: newPriceFrom.trim(),
                                                }
                                                : pr,
                                        ),
                                        {
                                            amount: newPriceAmount.trim(),
                                            currency: "EUR",
                                            from: newPriceFrom.trim(),
                                            to: null,
                                            isCurrent: true,
                                        },
                                    ],
                                },
                        ),
                    },
            ),
        );
        setNewPriceFrom("");
        setNewPriceAmount("");
        setAddingPrice(false);
    }

    return (
        <div className="w-full">
            <div className="mb-10">
                <p
                    className="text-xs tracking-[0.2em] uppercase text-muted-foreground mb-2"
                    style={mono}
                >
                    Photography Studio
                </p>
                <h1 className="text-2xl font-semibold text-foreground tracking-tight">
                    Packages & Pricing
                </h1>
            </div>

            <div className="grid grid-cols-3 border border-border rounded-xl overflow-hidden bg-card">
                {/* ── Col 1 — Categories ── */}
                <div className="border-r border-border flex flex-col">
                    <div className="px-5 py-4 border-b border-border flex items-center justify-between">
            <span
                className="text-[10px] tracking-[0.18em] uppercase text-muted-foreground"
                style={mono}
            >
              Category
            </span>
                        {!addingCategory && (
                            <button
                                onClick={() => setAddingCategory(true)}
                                className="w-5 h-5 flex items-center justify-center rounded-md text-muted-foreground hover:text-foreground hover:bg-secondary transition-colors"
                            >
                                <Plus size={13} />
                            </button>
                        )}
                    </div>
                    <ul className="flex-1">
                        {categories.map((cat) => {
                            const isActive = cat.id === selectedCategoryId;
                            return (
                                <li key={cat.id}>
                                    <button
                                        onClick={() => selectCategory(cat.id)}
                                        className={[
                                            "w-full text-left px-5 py-4 flex items-center gap-3 transition-all duration-150 border-b border-border",
                                            isActive
                                                ? "bg-primary/5 text-foreground"
                                                : "text-muted-foreground hover:bg-secondary hover:text-foreground",
                                        ].join(" ")}
                                    >
                    <span
                        className={[
                            "text-base leading-none",
                            isActive
                                ? "text-primary"
                                : "text-muted-foreground",
                        ].join(" ")}
                    >
                      {cat.icon}
                    </span>
                                        <span className="text-sm font-medium">
                      {cat.name}
                    </span>
                                        {isActive && (
                                            <span className="ml-auto w-1.5 h-1.5 rounded-full bg-primary" />
                                        )}
                                    </button>
                                </li>
                            );
                        })}
                    </ul>
                    {/* Inline create form */}
                    {addingCategory && (
                        <div className="border-t border-border px-4 py-4 flex flex-col gap-3 bg-muted/40">
                            <Field
                                label="Category name"
                                value={newCatName}
                                onChange={setNewCatName}
                                placeholder="e.g. Portrait"
                                autoFocus
                            />
                            <div className="flex gap-2">
                                <button
                                    onClick={submitCategory}
                                    disabled={!newCatName.trim()}
                                    className="flex-1 flex items-center justify-center gap-1.5 py-2 rounded-lg bg-primary text-primary-foreground text-xs font-medium disabled:opacity-40 hover:opacity-90 transition-opacity"
                                >
                                    <Check size={12} /> Add
                                </button>
                                <button
                                    onClick={() => {
                                        setAddingCategory(false);
                                        setNewCatName("");
                                    }}
                                    className="px-3 py-2 rounded-lg border border-border text-muted-foreground text-xs hover:bg-secondary transition-colors"
                                >
                                    <X size={12} />
                                </button>
                            </div>
                        </div>
                    )}
                </div>

                {/* ── Col 2 — Packages ── */}
                <div className="border-r border-border flex flex-col">
                    <div className="px-5 py-4 border-b border-border flex items-center justify-between">
            <span
                className="text-[10px] tracking-[0.18em] uppercase text-muted-foreground"
                style={mono}
            >
              Package
            </span>
                        {!addingPackage && (
                            <button
                                onClick={() => setAddingPackage(true)}
                                className="w-5 h-5 flex items-center justify-center rounded-md text-muted-foreground hover:text-foreground hover:bg-secondary transition-colors"
                            >
                                <Plus size={13} />
                            </button>
                        )}
                    </div>
                    <ul className="flex-1">
                        {selectedCategory.packages.map((pkg) => {
                            const isActive = pkg.id === selectedPackage?.id;
                            const isEditing = editingPackageId === pkg.id;
                            const currentPrice = pkg.prices.find(
                                (p) => p.isCurrent,
                            );
                            return (
                                <li key={pkg.id}>
                                    <div
                                        role="button"
                                        tabIndex={0}
                                        onClick={() => {
                                            setSelectedPackageId(pkg.id);
                                            setAddingPrice(false);
                                            if (editingPackageId !== pkg.id) {
                                                setEditingPackageId(null);
                                                setPkgEditDraft(null);
                                            }
                                        }}
                                        onKeyDown={(e) => {
                                            if (e.key === "Enter" || e.key === " ") {
                                                setSelectedPackageId(pkg.id);
                                                setAddingPrice(false);
                                            }
                                        }}
                                        className={[
                                            "group w-full text-left px-5 py-4 border-b border-border transition-all duration-150 cursor-pointer",
                                            isActive
                                                ? "bg-primary/5"
                                                : "hover:bg-secondary",
                                        ].join(" ")}
                                    >
                                        <div className="flex items-start justify-between gap-2">
                                            <div className="min-w-0 flex-1">
                                                <p
                                                    className={[
                                                        "text-sm font-medium",
                                                        isActive
                                                            ? "text-foreground"
                                                            : "text-muted-foreground",
                                                    ].join(" ")}
                                                >
                                                    {pkg.name}
                                                </p>
                                                <p
                                                    className="text-xs text-muted-foreground mt-0.5"
                                                    style={mono}
                                                >
                                                    {pkg.duration} · {pkg.photos} photos
                                                </p>
                                                {pkg.description && (
                                                    <p className="text-xs text-muted-foreground mt-1 truncate">
                                                        {pkg.description}
                                                    </p>
                                                )}
                                            </div>
                                            <div className="flex items-center gap-1 shrink-0">
                                                {currentPrice && (
                                                    <span
                                                        className="text-xs"
                                                        style={{
                                                            ...mono,
                                                            color: isActive
                                                                ? "var(--primary)"
                                                                : "var(--muted-foreground)",
                                                        }}
                                                    >
                            {currentPrice.amount}{" "}
                                                        {currentPrice.currency}
                          </span>
                                                )}
                                                <button
                                                    onClick={(e) => {
                                                        e.stopPropagation();
                                                        startEditPackage(pkg);
                                                    }}
                                                    className={[
                                                        "w-6 h-6 flex items-center justify-center rounded-md text-muted-foreground hover:text-foreground hover:bg-secondary transition-all",
                                                        isEditing
                                                            ? "opacity-100"
                                                            : "opacity-0 group-hover:opacity-100",
                                                    ].join(" ")}
                                                    title="Edit package"
                                                >
                                                    <Pencil size={11} />
                                                </button>
                                                <button
                                                    onClick={(e) => {
                                                        e.stopPropagation();
                                                        deletePackage(pkg.id);
                                                    }}
                                                    className="w-6 h-6 flex items-center justify-center rounded-md text-muted-foreground hover:text-red-600 hover:bg-red-50 transition-all opacity-0 group-hover:opacity-100"
                                                    title="Delete package"
                                                >
                                                    <Trash2 size={11} />
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                    {/* Inline edit panel */}
                                    {isEditing && pkgEditDraft && (
                                        <div className="border-b border-border px-4 py-4 flex flex-col gap-3 bg-muted/40">
                                            <Field
                                                label="Name"
                                                value={pkgEditDraft.name}
                                                onChange={(v) =>
                                                    setPkgEditDraft((d) =>
                                                        d ? { ...d, name: v } : d,
                                                    )
                                                }
                                                placeholder="Package name"
                                                autoFocus
                                            />
                                            <Field
                                                label="Description"
                                                value={pkgEditDraft.description}
                                                onChange={(v) =>
                                                    setPkgEditDraft((d) =>
                                                        d ? { ...d, description: v } : d,
                                                    )
                                                }
                                                placeholder="Short description"
                                            />
                                            <Field
                                                label="Jotform alias"
                                                value={pkgEditDraft.jotformAlias}
                                                onChange={(v) =>
                                                    setPkgEditDraft((d) =>
                                                        d ? { ...d, jotformAlias: v } : d,
                                                    )
                                                }
                                                placeholder="e.g. tourist_a"
                                            />
                                            <div className="flex gap-2">
                                                <button
                                                    onClick={savePackage}
                                                    disabled={!pkgEditDraft.name.trim()}
                                                    className="flex-1 flex items-center justify-center gap-1.5 py-2 rounded-lg bg-primary text-primary-foreground text-xs font-medium disabled:opacity-40 hover:opacity-90 transition-opacity"
                                                >
                                                    <Check size={12} /> Save
                                                </button>
                                                <button
                                                    onClick={() => {
                                                        setEditingPackageId(null);
                                                        setPkgEditDraft(null);
                                                    }}
                                                    className="px-3 py-2 rounded-lg border border-border text-muted-foreground text-xs hover:bg-secondary transition-colors"
                                                >
                                                    <X size={12} />
                                                </button>
                                            </div>
                                        </div>
                                    )}
                                </li>
                            );
                        })}
                        {selectedCategory.packages.length === 0 &&
                            !addingPackage && (
                                <li
                                    className="px-5 py-6 text-center text-xs text-muted-foreground"
                                    style={mono}
                                >
                                    No packages yet
                                </li>
                            )}
                    </ul>
                    {addingPackage && (
                        <div className="border-t border-border px-4 py-4 flex flex-col gap-3 bg-muted/40">
                            <Field
                                label="Package name"
                                value={newPkgName}
                                onChange={setNewPkgName}
                                placeholder="e.g. Package D"
                                autoFocus
                            />
                            <div className="grid grid-cols-2 gap-2">
                                <Field
                                    label="Duration"
                                    value={newPkgDuration}
                                    onChange={setNewPkgDuration}
                                    placeholder="e.g. 2 hours"
                                />
                                <Field
                                    label="Photos"
                                    value={newPkgPhotos}
                                    onChange={setNewPkgPhotos}
                                    placeholder="e.g. 40"
                                    type="number"
                                />
                            </div>
                            <div className="flex gap-2">
                                <button
                                    onClick={submitPackage}
                                    disabled={!newPkgName.trim()}
                                    className="flex-1 flex items-center justify-center gap-1.5 py-2 rounded-lg bg-primary text-primary-foreground text-xs font-medium disabled:opacity-40 hover:opacity-90 transition-opacity"
                                >
                                    <Check size={12} /> Add
                                </button>
                                <button
                                    onClick={() => {
                                        setAddingPackage(false);
                                        setNewPkgName("");
                                        setNewPkgDuration("");
                                        setNewPkgPhotos("");
                                    }}
                                    className="px-3 py-2 rounded-lg border border-border text-muted-foreground text-xs hover:bg-secondary transition-colors"
                                >
                                    <X size={12} />
                                </button>
                            </div>
                        </div>
                    )}
                </div>

                {/* ── Col 3 — Price history ── */}
                <div className="flex flex-col">
                    <div className="px-5 py-4 border-b border-border flex items-center justify-between">
            <span
                className="text-[10px] tracking-[0.18em] uppercase text-muted-foreground"
                style={mono}
            >
              Pricing
            </span>
                        {!addingPrice && selectedPackage && (
                            <button
                                onClick={() => setAddingPrice(true)}
                                className="w-5 h-5 flex items-center justify-center rounded-md text-muted-foreground hover:text-foreground hover:bg-secondary transition-colors"
                            >
                                <Plus size={13} />
                            </button>
                        )}
                    </div>
                    <ul className="flex-1">
                        {selectedPackage?.prices.map((price, i) => (
                            <li
                                key={i}
                                className={[
                                    "px-5 py-4 border-b border-border flex items-center justify-between gap-4 transition-all duration-150",
                                    price.isCurrent ? "bg-primary/5" : "",
                                ].join(" ")}
                            >
                                <div className="flex items-center gap-2.5 min-w-0">
                                    {price.isCurrent ? (
                                        <span className="flex items-center justify-center w-4 h-4 rounded-full bg-primary shrink-0">
                      <Check
                          size={10}
                          className="text-white"
                          strokeWidth={3}
                      />
                    </span>
                                    ) : (
                                        <span className="w-4 h-4 rounded-full border border-border shrink-0" />
                                    )}
                                    <div className="min-w-0">
                                        <div className="flex items-center gap-2 flex-wrap">
                      <span
                          className="text-xs"
                          style={{
                              ...mono,
                              color: price.isCurrent
                                  ? "var(--foreground)"
                                  : "var(--muted-foreground)",
                          }}
                      >
                        {price.from} → {price.to ?? "present"}
                      </span>
                                            {price.isCurrent && (
                                                <span
                                                    className="text-[10px] px-1.5 py-0.5 rounded-sm bg-zinc-100 text-zinc-500 tracking-wide"
                                                    style={mono}
                                                >
                          current
                        </span>
                                            )}
                                        </div>
                                    </div>
                                </div>
                                <div
                                    className="text-right shrink-0"
                                    style={mono}
                                >
                  <span
                      className={[
                          "text-sm font-medium",
                          price.isCurrent
                              ? "text-foreground"
                              : "text-muted-foreground",
                      ].join(" ")}
                  >
                    {price.amount}
                  </span>
                                    <span className="text-xs text-muted-foreground ml-1">
                    {price.currency}
                  </span>
                                </div>
                            </li>
                        ))}
                        {(!selectedPackage ||
                                selectedPackage.prices.length === 0) &&
                            !addingPrice && (
                                <li
                                    className="px-5 py-6 text-center text-xs text-muted-foreground"
                                    style={mono}
                                >
                                    No prices yet
                                </li>
                            )}
                    </ul>
                    {addingPrice && (
                        <div className="border-t border-border px-4 py-4 flex flex-col gap-3 bg-muted/40">
                            <Field
                                label="Effective from (MM/YYYY)"
                                value={newPriceFrom}
                                onChange={setNewPriceFrom}
                                placeholder="e.g. 01/2027"
                                autoFocus
                            />
                            <div className="flex gap-2 items-end">
                                <div className="flex-1">
                                    <Field
                                        label="Price (EUR)"
                                        value={newPriceAmount}
                                        onChange={setNewPriceAmount}
                                        placeholder="e.g. 350"
                                        type="number"
                                    />
                                </div>
                                <span
                                    className="text-xs text-muted-foreground pb-2.5"
                                    style={mono}
                                >
                  EUR
                </span>
                            </div>
                            <div className="flex gap-2">
                                <button
                                    onClick={submitPrice}
                                    disabled={
                                        !newPriceFrom.trim() ||
                                        !newPriceAmount.trim()
                                    }
                                    className="flex-1 flex items-center justify-center gap-1.5 py-2 rounded-lg bg-primary text-primary-foreground text-xs font-medium disabled:opacity-40 hover:opacity-90 transition-opacity"
                                >
                                    <Check size={12} /> Add
                                </button>
                                <button
                                    onClick={() => {
                                        setAddingPrice(false);
                                        setNewPriceFrom("");
                                        setNewPriceAmount("");
                                    }}
                                    className="px-3 py-2 rounded-lg border border-border text-muted-foreground text-xs hover:bg-secondary transition-colors"
                                >
                                    <X size={12} />
                                </button>
                            </div>
                        </div>
                    )}
                </div>
            </div>

            <p
                className="mt-5 text-xs text-muted-foreground text-center"
                style={mono}
            >
                Select a category → package → view price history · use +
                to add new entries
            </p>

            <Palette />
        </div>
    );
}

// ─── Page 2 — Team & Commissions ──────────────────────────────────────────────

const categoryColors: Record<string, string> = {
    Tourist: "bg-sky-100 text-sky-700",
    Wedding: "bg-rose-100 text-rose-700",
    Business: "bg-amber-100 text-amber-700",
};

const ROLES = [
    "Photographer",
    "Senior Photographer",
    "Junior Photographer",
    "Sales Manager",
    "Studio Manager",
    "Retoucher",
    "Assistant",
];

function CommissionsPage() {
    const [members, setMembers] =
        useState<Member[]>(initialMembers);
    const [selectedId, setSelectedId] = useState<string>(
        initialMembers[0].id,
    );
    const [editingMemberId, setEditingMemberId] = useState<
        string | null
    >(null);
    const [editDraft, setEditDraft] = useState<{
        name: string;
        role: string;
        email: string;
    } | null>(null);

    // invite
    const [showInvite, setShowInvite] = useState(false);
    const [inviteEmail, setInviteEmail] = useState("");
    const [inviteRole, setInviteRole] = useState(ROLES[0]);
    const [inviteSent, setInviteSent] = useState(false);

    const selectedMember = members.find(
        (m) => m.id === selectedId,
    )!;

    function startEditMember(m: Member) {
        setEditingMemberId(m.id);
        setEditDraft({
            name: m.name,
            role: m.role,
            email: m.email,
        });
    }

    function saveMember() {
        if (!editDraft || !editingMemberId) return;
        setMembers((prev) =>
            prev.map((m) =>
                m.id === editingMemberId ? { ...m, ...editDraft } : m,
            ),
        );
        setEditingMemberId(null);
        setEditDraft(null);
    }

    function cancelEdit() {
        setEditingMemberId(null);
        setEditDraft(null);
    }

    function sendInvite() {
        if (!inviteEmail.trim()) return;
        setInviteSent(true);
        setTimeout(() => {
            setInviteSent(false);
            setShowInvite(false);
            setInviteEmail("");
            setInviteRole(ROLES[0]);
        }, 2000);
    }

    function updateCommission(
        memberId: string,
        packageId: string,
        field: "value" | "type",
        val: string,
    ) {
        setMembers((prev) =>
            prev.map((m) => {
                if (m.id !== memberId) return m;
                return {
                    ...m,
                    commissions: m.commissions.map((c) =>
                        c.packageId === packageId
                            ? { ...c, [field]: val }
                            : c,
                    ),
                };
            }),
        );
    }

    function addCommission(memberId: string, packageId: string) {
        const pkg = allPackages.find((p) => p.id === packageId);
        if (!pkg) return;
        setMembers((prev) =>
            prev.map((m) => {
                if (m.id !== memberId) return m;
                if (
                    m.commissions.find((c) => c.packageId === packageId)
                )
                    return m;
                return {
                    ...m,
                    commissions: [
                        ...m.commissions,
                        {
                            packageId,
                            packageName: pkg.name,
                            categoryName: pkg.categoryName,
                            value: "0",
                            type: "%",
                        },
                    ],
                };
            }),
        );
    }

    function removeCommission(
        memberId: string,
        packageId: string,
    ) {
        setMembers((prev) =>
            prev.map((m) =>
                m.id !== memberId
                    ? m
                    : {
                        ...m,
                        commissions: m.commissions.filter(
                            (c) => c.packageId !== packageId,
                        ),
                    },
            ),
        );
    }

    const usedPackageIds = new Set(
        selectedMember.commissions.map((c) => c.packageId),
    );
    const availablePackages = allPackages.filter(
        (p) => !usedPackageIds.has(p.id),
    );

    return (
        <div className="w-full">
            <div className="mb-10">
                <p
                    className="text-xs tracking-[0.2em] uppercase text-muted-foreground mb-2"
                    style={mono}
                >
                    Photography Studio
                </p>
                <h1 className="text-2xl font-semibold text-foreground tracking-tight">
                    Team & Commissions
                </h1>
            </div>

            <div className="grid grid-cols-[280px_1fr] gap-5 items-start">
                {/* Left — Member list */}
                <div className="border border-border rounded-xl overflow-hidden bg-card">
                    <div className="px-5 py-4 border-b border-border flex items-center justify-between">
            <span
                className="text-[10px] tracking-[0.18em] uppercase text-muted-foreground"
                style={mono}
            >
              Members
            </span>
                        {!showInvite && (
                            <button
                                onClick={() => setShowInvite(true)}
                                className="flex items-center gap-1 text-[11px] text-muted-foreground hover:text-foreground transition-colors"
                                style={mono}
                            >
                                <Plus size={12} /> Invite
                            </button>
                        )}
                    </div>
                    <ul>
                        {members.map((m) => {
                            const isActive = m.id === selectedId;
                            const isEditing = editingMemberId === m.id;
                            return (
                                <li
                                    key={m.id}
                                    className={[
                                        "border-b border-border last:border-b-0 transition-colors",
                                        isActive ? "bg-primary/5" : "",
                                    ].join(" ")}
                                >
                                    {isEditing && editDraft ? (
                                        /* Inline edit form */
                                        <div className="px-4 py-3 flex flex-col gap-2">
                                            {(["name", "role", "email"] as const).map(
                                                (field) => (
                                                    <input
                                                        key={field}
                                                        value={editDraft[field]}
                                                        onChange={(e) =>
                                                            setEditDraft({
                                                                ...editDraft,
                                                                [field]: e.target.value,
                                                            })
                                                        }
                                                        placeholder={
                                                            field.charAt(0).toUpperCase() +
                                                            field.slice(1)
                                                        }
                                                        className="w-full text-xs px-2.5 py-1.5 rounded-md border border-border bg-background text-foreground outline-none focus:border-primary transition-colors"
                                                        style={mono}
                                                    />
                                                ),
                                            )}
                                            <div className="flex gap-2 mt-1">
                                                <button
                                                    onClick={saveMember}
                                                    className="flex-1 flex items-center justify-center gap-1.5 py-1.5 rounded-md bg-primary text-primary-foreground text-xs font-medium transition-opacity hover:opacity-80"
                                                >
                                                    <Save size={11} /> Save
                                                </button>
                                                <button
                                                    onClick={cancelEdit}
                                                    className="flex-1 flex items-center justify-center gap-1.5 py-1.5 rounded-md border border-border text-muted-foreground text-xs hover:bg-secondary transition-colors"
                                                >
                                                    <X size={11} /> Cancel
                                                </button>
                                            </div>
                                        </div>
                                    ) : (
                                        <div
                                            role="button"
                                            tabIndex={0}
                                            className="w-full text-left px-4 py-3.5 flex items-start justify-between gap-2 group hover:bg-secondary transition-colors cursor-pointer"
                                            onClick={() => {
                                                setSelectedId(m.id);
                                                cancelEdit();
                                            }}
                                            onKeyDown={(e) => {
                                                if (
                                                    e.key === "Enter" ||
                                                    e.key === " "
                                                ) {
                                                    setSelectedId(m.id);
                                                    cancelEdit();
                                                }
                                            }}
                                        >
                                            <div className="min-w-0">
                                                <p
                                                    className={[
                                                        "text-sm font-medium truncate",
                                                        isActive
                                                            ? "text-foreground"
                                                            : "text-muted-foreground",
                                                    ].join(" ")}
                                                >
                                                    {m.name}
                                                </p>
                                                <p className="text-xs text-muted-foreground truncate">
                                                    {m.role}
                                                </p>
                                                <p
                                                    className="text-[11px] text-muted-foreground truncate mt-0.5"
                                                    style={mono}
                                                >
                                                    {m.email}
                                                </p>
                                            </div>
                                            <div className="flex items-center gap-1 shrink-0 mt-0.5">
                                                <button
                                                    onClick={(e) => {
                                                        e.stopPropagation();
                                                        setSelectedId(m.id);
                                                        startEditMember(m);
                                                    }}
                                                    className="p-1 rounded hover:bg-border transition-colors text-muted-foreground hover:text-foreground opacity-0 group-hover:opacity-100"
                                                >
                                                    <Pencil size={12} />
                                                </button>
                                                {isActive && (
                                                    <ChevronRight
                                                        size={13}
                                                        className="text-primary"
                                                    />
                                                )}
                                            </div>
                                        </div>
                                    )}
                                </li>
                            );
                        })}
                    </ul>

                    {/* Invite form */}
                    {showInvite && (
                        <div className="border-t border-border px-4 py-4 bg-muted/40 flex flex-col gap-3">
                            <div className="flex items-center gap-2 mb-1">
                                <Mail
                                    size={13}
                                    className="text-muted-foreground"
                                />
                                <span className="text-xs font-medium text-foreground">
                  Invite a member
                </span>
                            </div>

                            {/* Email */}
                            <div className="flex flex-col gap-1">
                                <label
                                    className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground"
                                    style={mono}
                                >
                                    Email address
                                </label>
                                <input
                                    type="email"
                                    value={inviteEmail}
                                    onChange={(e) =>
                                        setInviteEmail(e.target.value)
                                    }
                                    placeholder="name@studio.com"
                                    className="w-full text-xs px-2.5 py-2 rounded-lg border border-border bg-card text-foreground outline-none focus:border-primary transition-colors placeholder:text-muted-foreground/50"
                                    style={mono}
                                    onKeyDown={(e) => {
                                        if (e.key === "Enter") sendInvite();
                                    }}
                                />
                            </div>

                            {/* Role */}
                            <div className="flex flex-col gap-1">
                                <label
                                    className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground"
                                    style={mono}
                                >
                                    Role
                                </label>
                                <select
                                    value={inviteRole}
                                    onChange={(e) =>
                                        setInviteRole(e.target.value)
                                    }
                                    className="w-full text-xs px-2.5 py-2 rounded-lg border border-border bg-card text-foreground outline-none focus:border-primary transition-colors"
                                    style={mono}
                                >
                                    {ROLES.map((r) => (
                                        <option key={r} value={r}>
                                            {r}
                                        </option>
                                    ))}
                                </select>
                            </div>

                            {/* Actions */}
                            <div className="flex gap-2 mt-1">
                                <button
                                    onClick={sendInvite}
                                    disabled={!inviteEmail.trim() || inviteSent}
                                    className={[
                                        "flex-1 flex items-center justify-center gap-1.5 py-2 rounded-lg text-xs font-medium transition-all",
                                        inviteSent
                                            ? "bg-emerald-500 text-white"
                                            : "bg-primary text-primary-foreground hover:opacity-90 disabled:opacity-40",
                                    ].join(" ")}
                                >
                                    {inviteSent ? (
                                        <>
                                            <Check size={12} /> Sent!
                                        </>
                                    ) : (
                                        <>
                                            <Send size={11} /> Send invite
                                        </>
                                    )}
                                </button>
                                <button
                                    onClick={() => {
                                        setShowInvite(false);
                                        setInviteEmail("");
                                        setInviteRole(ROLES[0]);
                                    }}
                                    className="px-3 py-2 rounded-lg border border-border text-muted-foreground text-xs hover:bg-secondary transition-colors"
                                >
                                    <X size={12} />
                                </button>
                            </div>
                        </div>
                    )}
                </div>

                {/* Right — Commissions */}
                <div className="border border-border rounded-xl overflow-hidden bg-card">
                    {/* Member header */}
                    <div className="px-6 py-4 border-b border-border flex items-center justify-between gap-4">
                        <div>
                            <p className="text-sm font-semibold text-foreground">
                                {selectedMember.name}
                            </p>
                            <p className="text-xs text-muted-foreground">
                                {selectedMember.role} · {selectedMember.email}
                            </p>
                        </div>
                        <span
                            className="text-[10px] tracking-[0.18em] uppercase text-muted-foreground"
                            style={mono}
                        >
              {selectedMember.commissions.length} packages
            </span>
                    </div>

                    {/* Column headers */}
                    <div className="grid grid-cols-[1fr_120px_140px_32px] gap-3 px-6 py-2.5 border-b border-border bg-muted">
                        {["Package", "Category", "Commission", ""].map(
                            (h) => (
                                <span
                                    key={h}
                                    className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground"
                                    style={mono}
                                >
                  {h}
                </span>
                            ),
                        )}
                    </div>

                    {/* Commission rows */}
                    <ul>
                        {selectedMember.commissions.map((c) => (
                            <li
                                key={c.packageId}
                                className="grid grid-cols-[1fr_120px_140px_32px] gap-3 items-center px-6 py-3.5 border-b border-border last:border-b-0 hover:bg-secondary/50 transition-colors group"
                            >
                <span className="text-sm text-foreground font-medium truncate">
                  {c.packageName}
                </span>
                                <span
                                    className={[
                                        "text-[11px] font-medium px-2 py-0.5 rounded-full inline-block w-fit",
                                        categoryColors[c.categoryName] ??
                                        "bg-gray-100 text-gray-600",
                                    ].join(" ")}
                                    style={mono}
                                >
                  {c.categoryName}
                </span>
                                {/* Commission input + type toggle */}
                                <div className="flex items-center gap-1.5">
                                    <input
                                        type="number"
                                        min="0"
                                        value={c.value}
                                        onChange={(e) =>
                                            updateCommission(
                                                selectedMember.id,
                                                c.packageId,
                                                "value",
                                                e.target.value,
                                            )
                                        }
                                        className="w-16 text-right text-sm px-2 py-1 rounded-md border border-border bg-background text-foreground outline-none focus:border-primary transition-colors"
                                        style={mono}
                                    />
                                    {/* % / EUR toggle */}
                                    <div className="flex rounded-md border border-border overflow-hidden shrink-0">
                                        <button
                                            onClick={() =>
                                                updateCommission(
                                                    selectedMember.id,
                                                    c.packageId,
                                                    "type",
                                                    "%",
                                                )
                                            }
                                            className={[
                                                "px-2 py-1 text-xs flex items-center transition-colors",
                                                c.type === "%"
                                                    ? "bg-primary text-primary-foreground"
                                                    : "text-muted-foreground hover:bg-secondary",
                                            ].join(" ")}
                                        >
                                            <Percent size={11} />
                                        </button>
                                        <button
                                            onClick={() =>
                                                updateCommission(
                                                    selectedMember.id,
                                                    c.packageId,
                                                    "type",
                                                    "EUR",
                                                )
                                            }
                                            className={[
                                                "px-2 py-1 text-xs flex items-center border-l border-border transition-colors",
                                                c.type === "EUR"
                                                    ? "bg-primary text-primary-foreground"
                                                    : "text-muted-foreground hover:bg-secondary",
                                            ].join(" ")}
                                        >
                                            <Euro size={11} />
                                        </button>
                                    </div>
                                </div>
                                <button
                                    onClick={() =>
                                        removeCommission(
                                            selectedMember.id,
                                            c.packageId,
                                        )
                                    }
                                    className="p-1 rounded text-muted-foreground hover:text-foreground hover:bg-border transition-colors opacity-0 group-hover:opacity-100"
                                >
                                    <X size={13} />
                                </button>
                            </li>
                        ))}
                    </ul>

                    {/* Add package row */}
                    {availablePackages.length > 0 && (
                        <div className="px-6 py-3 border-t border-border bg-muted/50">
                            <div className="flex items-center gap-3">
                <span
                    className="text-xs text-muted-foreground shrink-0"
                    style={mono}
                >
                  Add package
                </span>
                                <select
                                    className="flex-1 text-xs px-2.5 py-1.5 rounded-md border border-border bg-background text-foreground outline-none focus:border-primary transition-colors"
                                    style={mono}
                                    defaultValue=""
                                    onChange={(e) => {
                                        if (e.target.value) {
                                            addCommission(
                                                selectedMember.id,
                                                e.target.value,
                                            );
                                            e.target.value = "";
                                        }
                                    }}
                                >
                                    <option value="" disabled>
                                        Select a package…
                                    </option>
                                    {initialPricingData.map((cat) => (
                                        <optgroup key={cat.id} label={cat.name}>
                                            {cat.packages
                                                .filter(
                                                    (p) => !usedPackageIds.has(p.id),
                                                )
                                                .map((p) => (
                                                    <option key={p.id} value={p.id}>
                                                        {p.name}
                                                    </option>
                                                ))}
                                        </optgroup>
                                    ))}
                                </select>
                            </div>
                        </div>
                    )}
                </div>
            </div>
        </div>
    );
}

// ─── Appointment types & data ─────────────────────────────────────────────────

interface Appointment {
    id: string;
    date: string; // "YYYY-MM-DD"
    time: string; // "HH:MM"
    location: string;
    photographerId: string;
    packageName: string;
    categoryName: string;
    durationHours: number;
    client: { name: string; email: string; social: string };
    info: {
        persons: number;
        foundUs: string;
        style: "couple" | "family" | "solo" | "group";
    };
    notes: string;
    addons: AppointmentAddon[];
}

const PHOTOGRAPHER_COLORS: Record<
    string,
    { bg: string; text: string; dot: string; light: string }
> = {
    m1: {
        bg: "bg-blue-500",
        text: "text-blue-700",
        dot: "#3b82f6",
        light: "bg-blue-50 border-blue-200",
    },
    m2: {
        bg: "bg-emerald-500",
        text: "text-emerald-700",
        dot: "#10b981",
        light: "bg-emerald-50 border-emerald-200",
    },
    m3: {
        bg: "bg-violet-500",
        text: "text-violet-700",
        dot: "#8b5cf6",
        light: "bg-violet-50 border-violet-200",
    },
    m4: {
        bg: "bg-amber-500",
        text: "text-amber-700",
        dot: "#f59e0b",
        light: "bg-amber-50 border-amber-200",
    },
};

const STYLE_ICONS: Record<string, React.ReactNode> = {
    couple: <Heart size={11} />,
    family: <Users2 size={11} />,
    solo: <User size={11} />,
    group: <Camera size={11} />,
};

function addHours(time: string, hours: number): string {
    const [h, m] = time.split(":").map(Number);
    const total = h * 60 + m + Math.round(hours * 60);
    return `${String(Math.floor(total / 60) % 24).padStart(2, "0")}:${String(total % 60).padStart(2, "0")}`;
}

const initialAppointments: Appointment[] = [
    {
        id: "a1",
        date: "2026-07-03",
        time: "09:00",
        location: "Eiffel Tower",
        photographerId: "m1",
        packageName: "Package A",
        categoryName: "Tourist",
        durationHours: 1,
        client: {
            name: "Clara Benet",
            email: "clara@email.com",
            social: "@clarabenet",
        },
        info: { persons: 2, foundUs: "Instagram", style: "couple" },
        notes: "Prefer golden hour light",
        addons: [{ addonId: 1, quantity: 1 }, { addonId: 3, quantity: 1 }],
    },
    {
        id: "a2",
        date: "2026-07-03",
        time: "14:00",
        location: "Versailles Palace",
        photographerId: "m2",
        packageName: "Package B",
        categoryName: "Wedding",
        durationHours: 2,
        client: {
            name: "Thomas & Eva Petit",
            email: "thomas@email.com",
            social: "@thomaseva",
        },
        info: { persons: 2, foundUs: "Referral", style: "couple" },
        notes: "Outdoor ceremony, backup indoor venue booked",
        addons: [{ addonId: 5, quantity: 1 }, { addonId: 8, quantity: 1 }],
    },
    {
        id: "a3",
        date: "2026-07-03",
        time: "11:00",
        location: "Studio",
        photographerId: "m3",
        packageName: "Package A",
        categoryName: "Business",
        durationHours: 1,
        client: {
            name: "Arista Solutions",
            email: "hr@arista.com",
            social: "@aristaco",
        },
        info: { persons: 5, foundUs: "Google", style: "group" },
        notes: "Bring white seamless backdrop",
        addons: [],
    },
    {
        id: "a4",
        date: "2026-07-08",
        time: "18:30",
        location: "Eiffel Tower",
        photographerId: "m1",
        packageName: "Package B",
        categoryName: "Tourist",
        durationHours: 2,
        client: {
            name: "Yuki Tanaka",
            email: "yuki@mail.jp",
            social: "@yukitanaka",
        },
        info: { persons: 1, foundUs: "TripAdvisor", style: "solo" },
        notes: "Sunset session at Trocadéro",
        addons: [{ addonId: 1, quantity: 1 }],
    },
    {
        id: "a5",
        date: "2026-07-08",
        time: "10:00",
        location: "Louvre Museum",
        photographerId: "m4",
        packageName: "Package C",
        categoryName: "Wedding",
        durationHours: 4,
        client: {
            name: "Marc & Julie Haus",
            email: "marc.haus@email.com",
            social: "@marchJulie",
        },
        info: {
            persons: 2,
            foundUs: "Wedding fair",
            style: "couple",
        },
        notes: "Second photographer needed for ceremony",
        addons: [{ addonId: 8, quantity: 1 }, { addonId: 6, quantity: 1 }],
    },
    {
        id: "a6",
        date: "2026-07-12",
        time: "09:30",
        location: "Montmartre",
        photographerId: "m2",
        packageName: "Package C",
        categoryName: "Tourist",
        durationHours: 4,
        client: {
            name: "Familia Rodrigues",
            email: "rodrigues@mail.br",
            social: "@rodriguesfam",
        },
        info: { persons: 4, foundUs: "Facebook", style: "family" },
        notes: "Kids ages 6 and 9, need some patience!",
        addons: [{ addonId: 2, quantity: 2 }],
    },
    {
        id: "a7",
        date: "2026-07-12",
        time: "14:00",
        location: "Client Office",
        photographerId: "m3",
        packageName: "Package B",
        categoryName: "Business",
        durationHours: 2,
        client: {
            name: "Nexio Group",
            email: "comms@nexio.eu",
            social: "@nexiogroup",
        },
        info: { persons: 3, foundUs: "LinkedIn", style: "group" },
        notes: "CEO headshot priority",
        addons: [],
    },
    {
        id: "a8",
        date: "2026-07-16",
        time: "11:00",
        location: "Palais Royal",
        photographerId: "m1",
        packageName: "Package A",
        categoryName: "Wedding",
        durationHours: 1,
        client: {
            name: "Sofia & Rui Lima",
            email: "sofia.lima@email.com",
            social: "@sofiarui",
        },
        info: { persons: 2, foundUs: "Referral", style: "couple" },
        notes: "Civil ceremony only, 90 min",
        addons: [],
    },
    {
        id: "a9",
        date: "2026-07-16",
        time: "09:00",
        location: "Client Office",
        photographerId: "m4",
        packageName: "Package D",
        categoryName: "Business",
        durationHours: 8,
        client: {
            name: "Bloom Studio",
            email: "hello@bloom.studio",
            social: "@bloomstudio",
        },
        info: { persons: 8, foundUs: "Instagram", style: "group" },
        notes: "Full office tour + product shots",
        addons: [{ addonId: 1, quantity: 1 }, { addonId: 6, quantity: 1 }],
    },
    {
        id: "a10",
        date: "2026-07-16",
        time: "15:00",
        location: "Seine Riverbank",
        photographerId: "m2",
        packageName: "Package A",
        categoryName: "Tourist",
        durationHours: 1,
        client: {
            name: "James Walker",
            email: "j.walker@email.co.uk",
            social: "@jamesw_uk",
        },
        info: { persons: 1, foundUs: "Airbnb exp.", style: "solo" },
        notes: "One location, flexible timing",
        addons: [],
    },
    {
        id: "a11",
        date: "2026-07-22",
        time: "10:00",
        location: "Champs-Élysées",
        photographerId: "m1",
        packageName: "Package C",
        categoryName: "Wedding",
        durationHours: 4,
        client: {
            name: "Anna & Pierre Morin",
            email: "annamorin@email.com",
            social: "@annap_morin",
        },
        info: { persons: 2, foundUs: "Google", style: "couple" },
        notes: "Garden venue, 3 locations",
        addons: [{ addonId: 5, quantity: 1 }, { addonId: 7, quantity: 4 }],
    },
    {
        id: "a12",
        date: "2026-07-25",
        time: "08:00",
        location: "Louvre Museum",
        photographerId: "m3",
        packageName: "Package B",
        categoryName: "Tourist",
        durationHours: 2,
        client: {
            name: "Hana & Kenji Sato",
            email: "hana.sato@email.jp",
            social: "@hanakenji",
        },
        info: { persons: 2, foundUs: "Instagram", style: "couple" },
        notes: "Honeymoon trip, very relaxed vibe",
        addons: [],
    },
    {
        id: "a13",
        date: "2026-07-25",
        time: "14:30",
        location: "Studio",
        photographerId: "m4",
        packageName: "Package A",
        categoryName: "Business",
        durationHours: 1,
        client: {
            name: "Orin Consulting",
            email: "office@orin.fr",
            social: "@orinconsult",
        },
        info: { persons: 4, foundUs: "Referral", style: "group" },
        notes: "New brand identity, formal style",
        addons: [],
    },
    {
        id: "a14",
        date: "2026-08-05",
        time: "11:00",
        location: "Provence Vineyard",
        photographerId: "m2",
        packageName: "Package D",
        categoryName: "Wedding",
        durationHours: 8,
        client: {
            name: "Leo & Camille Voss",
            email: "leo.voss@email.de",
            social: "@leocamille",
        },
        info: {
            persons: 2,
            foundUs: "Wedding blog",
            style: "couple",
        },
        notes: "Destination — venue in Provence",
        addons: [{ addonId: 4, quantity: 2 }, { addonId: 5, quantity: 1 }, { addonId: 8, quantity: 1 }],
    },
    {
        id: "a15",
        date: "2026-08-05",
        time: "09:00",
        location: "Trocadéro",
        photographerId: "m1",
        packageName: "Package C",
        categoryName: "Tourist",
        durationHours: 4,
        client: {
            name: "Perez Family",
            email: "perez@email.es",
            social: "@perezbcn",
        },
        info: { persons: 5, foundUs: "Facebook", style: "family" },
        notes: "3 children, afternoon session",
        addons: [],
    },
    {
        id: "a16",
        date: "2026-08-12",
        time: "17:00",
        location: "Montmartre",
        photographerId: "m3",
        packageName: "Package A",
        categoryName: "Tourist",
        durationHours: 1,
        client: {
            name: "Nina Kovac",
            email: "nina.kovac@email.si",
            social: "@ninakovac",
        },
        info: { persons: 1, foundUs: "TripAdvisor", style: "solo" },
        notes: "Street photography style",
        addons: [{ addonId: 1, quantity: 1 }],
    },
    {
        id: "a17",
        date: "2026-08-12",
        time: "10:00",
        location: "Notre-Dame",
        photographerId: "m4",
        packageName: "Package B",
        categoryName: "Wedding",
        durationHours: 2,
        client: {
            name: "Seb & Ines Dupont",
            email: "seb.dupont@email.com",
            social: "@sebines",
        },
        info: { persons: 2, foundUs: "Instagram", style: "couple" },
        notes: "Church + reception, two venues",
        addons: [{ addonId: 8, quantity: 1 }],
    },
    {
        id: "a18",
        date: "2026-08-19",
        time: "09:00",
        location: "Studio",
        photographerId: "m2",
        packageName: "Package C",
        categoryName: "Business",
        durationHours: 4,
        client: {
            name: "Vera Health",
            email: "pr@verahealth.com",
            social: "@verahealth",
        },
        info: { persons: 6, foundUs: "LinkedIn", style: "group" },
        notes: "Medical team, formal attire",
        addons: [],
    },
    {
        id: "a19",
        date: "2026-09-03",
        time: "08:30",
        location: "Seine Riverbank",
        photographerId: "m1",
        packageName: "Package B",
        categoryName: "Tourist",
        durationHours: 2,
        client: {
            name: "Sam & Jo Chen",
            email: "samjo.chen@email.com",
            social: "@samjoc",
        },
        info: { persons: 2, foundUs: "Google", style: "couple" },
        notes: "Anniversary shoot",
        addons: [{ addonId: 1, quantity: 1 }, { addonId: 3, quantity: 1 }],
    },
    {
        id: "a20",
        date: "2026-09-03",
        time: "14:00",
        location: "Louvre Museum",
        photographerId: "m3",
        packageName: "Package D",
        categoryName: "Wedding",
        durationHours: 8,
        client: {
            name: "Mia & Finn Bauer",
            email: "mia.bauer@email.at",
            social: "@miafinn",
        },
        info: { persons: 2, foundUs: "Referral", style: "couple" },
        notes: "Destination wedding, Alps",
        addons: [{ addonId: 5, quantity: 1 }, { addonId: 6, quantity: 1 }],
    },
];

const MONTHS = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
];

// ─── Appointments List Page ───────────────────────────────────────────────────

function AppointmentsPage() {
    const [appointments, setAppointments] = useState<Appointment[]>(initialAppointments);
    const [filterPhotographer, setFilterPhotographer] = useState("all");
    const [filterMonth, setFilterMonth] = useState("all");
    const [expandedId, setExpandedId] = useState<string | null>(null);
    const [editingAddonsId, setEditingAddonsId] = useState<string | null>(null);
    // draft: addonId → quantity (0 = deselected)
    const [addonDraft, setAddonDraft] = useState<Record<number, number>>({});

    const months = [...new Set(appointments.map((a) => a.date.slice(0, 7)))].sort();

    const filtered = appointments
        .filter(
            (a) =>
                filterPhotographer === "all" ||
                a.photographerId === filterPhotographer,
        )
        .filter(
            (a) =>
                filterMonth === "all" || a.date.startsWith(filterMonth),
        )
        .sort((a, b) =>
            a.date !== b.date
                ? a.date.localeCompare(b.date)
                : a.time.localeCompare(b.time),
        );

    function formatDate(d: string) {
        return new Date(d + "T12:00:00").toLocaleDateString("en-GB", { weekday: "short", day: "numeric", month: "short" });
    }

    function openAddonEdit(appt: Appointment) {
        const draft: Record<number, number> = {};
        appt.addons.forEach((a) => { draft[a.addonId] = a.quantity; });
        setAddonDraft(draft);
        setEditingAddonsId(appt.id);
    }

    function saveAddons(apptId: string) {
        setAppointments((prev) =>
            prev.map((a) => a.id !== apptId ? a : {
                ...a,
                addons: Object.entries(addonDraft)
                    .filter(([, qty]) => qty > 0)
                    .map(([id, qty]) => ({ addonId: Number(id), quantity: qty })),
            })
        );
        setEditingAddonsId(null);
        setAddonDraft({});
    }

    function toggleAddon(id: number) {
        setAddonDraft((d) => ({ ...d, [id]: d[id] ? 0 : 1 }));
    }

    function setAddonQty(id: number, qty: number) {
        setAddonDraft((d) => ({ ...d, [id]: Math.max(1, qty) }));
    }

    function addonTotal(addons: AppointmentAddon[]) {
        return addons.reduce((sum, a) => {
            const def = initialAddons.find((x) => x.id === a.addonId);
            return sum + (def ? parseFloat(def.price) * a.quantity : 0);
        }, 0);
    }

    return (
        <div className="w-full">
            <div className="mb-8">
                <p
                    className="text-xs tracking-[0.2em] uppercase text-muted-foreground mb-2"
                    style={mono}
                >
                    Photography Studio
                </p>
                <h1 className="text-2xl font-semibold text-foreground tracking-tight">
                    Appointments
                </h1>
            </div>

            {/* Filters */}
            <div className="flex gap-3 mb-6">
                <select
                    value={filterPhotographer}
                    onChange={(e) =>
                        setFilterPhotographer(e.target.value)
                    }
                    className="text-sm px-3 py-2 rounded-lg border border-border bg-card text-foreground outline-none focus:border-primary transition-colors"
                    style={mono}
                >
                    <option value="all">All photographers</option>
                    {initialMembers.map((m) => (
                        <option key={m.id} value={m.id}>
                            {m.name}
                        </option>
                    ))}
                </select>
                <select
                    value={filterMonth}
                    onChange={(e) => setFilterMonth(e.target.value)}
                    className="text-sm px-3 py-2 rounded-lg border border-border bg-card text-foreground outline-none focus:border-primary transition-colors"
                    style={mono}
                >
                    <option value="all">All months</option>
                    {months.map((m) => {
                        const [y, mo] = m.split("-");
                        return (
                            <option key={m} value={m}>
                                {MONTHS[parseInt(mo) - 1]} {y}
                            </option>
                        );
                    })}
                </select>
                <span
                    className="ml-auto text-xs text-muted-foreground self-center"
                    style={mono}
                >
          {filtered.length} appointment
                    {filtered.length !== 1 ? "s" : ""}
        </span>
            </div>

            {/* List */}
            <div className="border border-border rounded-xl overflow-hidden bg-card">
                <div className="grid grid-cols-[180px_1fr_150px_160px] gap-4 px-5 py-3 border-b border-border bg-muted">
                    {[
                        "Date & Time",
                        "Client",
                        "Package",
                        "Photographer",
                    ].map((h) => (
                        <span
                            key={h}
                            className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground"
                            style={mono}
                        >
              {h}
            </span>
                    ))}
                </div>

                {filtered.length === 0 && (
                    <div className="px-5 py-12 text-center text-sm text-muted-foreground">
                        No appointments match your filters.
                    </div>
                )}

                {filtered.map((appt) => {
                    const photographer = initialMembers.find(
                        (m) => m.id === appt.photographerId,
                    );
                    const colors =
                        PHOTOGRAPHER_COLORS[appt.photographerId];
                    const isExpanded = expandedId === appt.id;
                    const endTime = addHours(
                        appt.time,
                        appt.durationHours,
                    );

                    return (
                        <div
                            key={appt.id}
                            className="border-b border-border last:border-b-0"
                        >
                            <button
                                onClick={() =>
                                    setExpandedId(isExpanded ? null : appt.id)
                                }
                                className={[
                                    "w-full grid grid-cols-[180px_1fr_150px_160px] gap-4 px-5 py-3.5 text-left transition-colors hover:bg-secondary/60",
                                    isExpanded ? "bg-secondary/40" : "",
                                ].join(" ")}
                            >
                                {/* Date + time */}
                                <div className="flex flex-col">
                  <span className="text-sm text-foreground font-medium">
                    {formatDate(appt.date)}
                  </span>
                                    <span
                                        className="text-xs text-muted-foreground mt-0.5"
                                        style={mono}
                                    >
                    {appt.time} → {endTime}
                  </span>
                                </div>

                                {/* Client + location */}
                                <div className="flex flex-col min-w-0">
                                    <div className="flex items-center gap-2">
                    <span className="text-sm font-medium text-foreground truncate">
                      {appt.client.name}
                    </span>
                                        <span className="flex items-center gap-1 text-[11px] text-muted-foreground shrink-0">
                      {STYLE_ICONS[appt.info.style]}
                                            <span style={mono}>
                        {appt.info.persons}p
                      </span>
                    </span>
                                    </div>
                                    <span className="text-xs text-muted-foreground truncate mt-0.5">
                    📍 {appt.location}
                  </span>
                                </div>

                                {/* Package */}
                                <div className="flex flex-col">
                                    <span className="text-sm text-foreground">{appt.packageName}</span>
                                    <span className="text-[11px] text-muted-foreground" style={mono}>
                    {appt.categoryName} · {appt.durationHours}h
                                        {appt.addons.length > 0 && (
                                            <span className="ml-1.5 px-1.5 py-0.5 rounded-sm bg-zinc-100 text-zinc-500">+{appt.addons.length} add-on{appt.addons.length > 1 ? "s" : ""}</span>
                                        )}
                  </span>
                                </div>

                                {/* Photographer */}
                                <div className="flex items-center gap-2">
                  <span
                      className={[
                          "w-2 h-2 rounded-full shrink-0",
                          colors?.bg ?? "bg-zinc-400",
                      ].join(" ")}
                  />
                                    <span className="text-sm text-foreground truncate">
                    {photographer?.name.split(" ")[0]}
                  </span>
                                    <ChevronRight
                                        size={13}
                                        className={[
                                            "ml-auto text-muted-foreground transition-transform duration-150",
                                            isExpanded ? "rotate-90" : "",
                                        ].join(" ")}
                                    />
                                </div>
                            </button>

                            {/* Expanded detail */}
                            {isExpanded && (
                                <>
                                    <div
                                        className={[
                                            "px-5 py-4 border-t border-border grid grid-cols-4 gap-5",
                                            colors?.light ?? "bg-zinc-50",
                                        ].join(" ")}
                                    >
                                        <div>
                                            <p className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-2" style={mono}>Client</p>
                                            <p className="text-sm font-medium text-foreground">{appt.client.name}</p>
                                            <p className="text-xs text-muted-foreground mt-0.5">{appt.client.email}</p>
                                            <p className="text-xs text-muted-foreground" style={mono}>{appt.client.social}</p>
                                        </div>
                                        <div>
                                            <p className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-2" style={mono}>Location & Time</p>
                                            <p className="text-sm font-medium text-foreground">{appt.location}</p>
                                            <p className="text-xs text-muted-foreground mt-0.5" style={mono}>{appt.time} – {endTime} ({appt.durationHours}h)</p>
                                        </div>
                                        <div>
                                            <p className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-2" style={mono}>Session</p>
                                            <div className="flex items-center gap-2 text-sm text-foreground mb-1">
                                                {STYLE_ICONS[appt.info.style]}
                                                <span className="capitalize">{appt.info.style} · {appt.info.persons} person{appt.info.persons > 1 ? "s" : ""}</span>
                                            </div>
                                            <p className="text-xs text-muted-foreground">Found via <span className="text-foreground">{appt.info.foundUs}</span></p>
                                        </div>
                                        <div>
                                            <p className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-2" style={mono}>Notes</p>
                                            <p className="text-sm text-foreground leading-relaxed">{appt.notes || "—"}</p>
                                        </div>
                                    </div>

                                    {/* Addons row */}
                                    <div className="border-t border-border px-5 py-4 bg-card">
                                        <div className="flex items-center justify-between mb-3">
                                            <p className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground" style={mono}>
                                                Add-ons{appt.addons.length > 0 && ` · ${appt.addons.length} selected · +€${addonTotal(appt.addons).toFixed(0)}`}
                                            </p>
                                            {editingAddonsId !== appt.id ? (
                                                <button
                                                    onClick={() => openAddonEdit(appt)}
                                                    className="flex items-center gap-1.5 text-xs text-muted-foreground hover:text-foreground px-2.5 py-1 rounded-md hover:bg-secondary transition-colors border border-border"
                                                >
                                                    <Pencil size={11} /> Edit add-ons
                                                </button>
                                            ) : (
                                                <div className="flex gap-2">
                                                    <button
                                                        onClick={() => saveAddons(appt.id)}
                                                        className="flex items-center gap-1.5 text-xs px-2.5 py-1 rounded-md bg-primary text-primary-foreground hover:opacity-90 transition-opacity"
                                                    >
                                                        <Check size={11} /> Save
                                                    </button>
                                                    <button
                                                        onClick={() => { setEditingAddonsId(null); setAddonDraft({}); }}
                                                        className="px-2.5 py-1 rounded-md border border-border text-xs text-muted-foreground hover:bg-secondary transition-colors"
                                                    >
                                                        <X size={11} />
                                                    </button>
                                                </div>
                                            )}
                                        </div>

                                        {/* View mode */}
                                        {editingAddonsId !== appt.id && (
                                            appt.addons.length === 0 ? (
                                                <p className="text-xs text-muted-foreground" style={mono}>No add-ons on this appointment.</p>
                                            ) : (
                                                <div className="flex flex-wrap gap-2">
                                                    {appt.addons.map((a) => {
                                                        const def = initialAddons.find((x) => x.id === a.addonId);
                                                        if (!def) return null;
                                                        return (
                                                            <span key={a.addonId} className="flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-secondary border border-border text-xs text-foreground" style={mono}>
                                {def.name}
                                                                {a.quantity > 1 && <span className="text-muted-foreground">×{a.quantity}</span>}
                                                                <span className="text-muted-foreground ml-1">€{(parseFloat(def.price) * a.quantity).toFixed(0)}</span>
                              </span>
                                                        );
                                                    })}
                                                </div>
                                            )
                                        )}

                                        {/* Edit mode */}
                                        {editingAddonsId === appt.id && (
                                            <div className="grid grid-cols-2 gap-2">
                                                {initialAddons.filter((a) => a.isActive).map((addon) => {
                                                    const selected = (addonDraft[addon.id] ?? 0) > 0;
                                                    const qty = addonDraft[addon.id] ?? 1;
                                                    return (
                                                        <div
                                                            key={addon.id}
                                                            className={["flex items-center gap-3 px-3 py-2.5 rounded-lg border transition-all cursor-pointer", selected ? "border-primary/40 bg-primary/5" : "border-border hover:bg-secondary"].join(" ")}
                                                            onClick={() => toggleAddon(addon.id)}
                                                        >
                                                            <div className={["w-4 h-4 rounded flex items-center justify-center shrink-0 border transition-all", selected ? "bg-primary border-primary" : "border-border"].join(" ")}>
                                                                {selected && <Check size={10} className="text-primary-foreground" strokeWidth={3} />}
                                                            </div>
                                                            <div className="flex-1 min-w-0">
                                                                <p className="text-xs font-medium text-foreground truncate">{addon.name}</p>
                                                                <p className="text-[11px] text-muted-foreground" style={mono}>€{addon.price}{addon.hasDuration ? ` · ${addon.durationMinutes}min` : ""}</p>
                                                            </div>
                                                            {selected && addon.hasQuantity && (
                                                                <div className="flex items-center gap-1" onClick={(e) => e.stopPropagation()}>
                                                                    <button onClick={() => setAddonQty(addon.id, qty - 1)} className="w-5 h-5 flex items-center justify-center rounded border border-border text-muted-foreground hover:bg-secondary text-xs">−</button>
                                                                    <span className="w-4 text-center text-xs text-foreground" style={mono}>{qty}</span>
                                                                    <button onClick={() => setAddonQty(addon.id, qty + 1)} className="w-5 h-5 flex items-center justify-center rounded border border-border text-muted-foreground hover:bg-secondary text-xs">+</button>
                                                                </div>
                                                            )}
                                                        </div>
                                                    );
                                                })}
                                            </div>
                                        )}
                                    </div>
                                </>
                            )}
                        </div>
                    );
                })}
            </div>
        </div>
    );
}

// ─── Calendar Page ────────────────────────────────────────────────────────────

function CalendarPage() {
    const today = new Date();
    const [year, setYear] = useState(2026);
    const [month, setMonth] = useState(6);
    const [filterPhotographer, setFilterPhotographer] =
        useState("all");
    const [selectedAppt, setSelectedAppt] = useState<
        string | null
    >(null);

    function prevMonth() {
        if (month === 0) {
            setMonth(11);
            setYear((y) => y - 1);
        } else setMonth((m) => m - 1);
    }
    function nextMonth() {
        if (month === 11) {
            setMonth(0);
            setYear((y) => y + 1);
        } else setMonth((m) => m + 1);
    }

    const startOffset =
        (new Date(year, month, 1).getDay() + 6) % 7;
    const daysInMonth = new Date(year, month + 1, 0).getDate();
    const monthStr = `${year}-${String(month + 1).padStart(2, "0")}`;

    const visibleAppts = initialAppointments.filter(
        (a) =>
            a.date.startsWith(monthStr) &&
            (filterPhotographer === "all" ||
                a.photographerId === filterPhotographer),
    );

    function apptsByDay(day: number) {
        const d = `${monthStr}-${String(day).padStart(2, "0")}`;
        return visibleAppts
            .filter((a) => a.date === d)
            .sort((a, b) => a.time.localeCompare(b.time));
    }

    const cells: (number | null)[] = [
        ...Array(startOffset).fill(null),
        ...Array.from({ length: daysInMonth }, (_, i) => i + 1),
    ];
    while (cells.length % 7 !== 0) cells.push(null);

    const selected = selectedAppt
        ? initialAppointments.find((a) => a.id === selectedAppt)
        : null;
    const selectedPhotographer = selected
        ? initialMembers.find(
            (m) => m.id === selected.photographerId,
        )
        : null;
    const selectedColors = selected
        ? PHOTOGRAPHER_COLORS[selected.photographerId]
        : null;

    return (
        <div className="w-full">
            <div className="mb-8">
                <p
                    className="text-xs tracking-[0.2em] uppercase text-muted-foreground mb-2"
                    style={mono}
                >
                    Photography Studio
                </p>
                <h1 className="text-2xl font-semibold text-foreground tracking-tight">
                    Calendar
                </h1>
            </div>

            {/* Controls */}
            <div className="flex items-center justify-between mb-5">
                <div className="flex items-center gap-3">
                    <button
                        onClick={prevMonth}
                        className="w-8 h-8 flex items-center justify-center rounded-lg border border-border hover:bg-secondary transition-colors text-muted-foreground hover:text-foreground"
                    >
                        <ChevronLeft size={15} />
                    </button>
                    <h2 className="text-base font-semibold text-foreground w-40 text-center">
                        {MONTHS[month]} {year}
                    </h2>
                    <button
                        onClick={nextMonth}
                        className="w-8 h-8 flex items-center justify-center rounded-lg border border-border hover:bg-secondary transition-colors text-muted-foreground hover:text-foreground"
                    >
                        <ChevronRight size={15} />
                    </button>
                </div>
                <div className="flex items-center gap-2">
                    {initialMembers.map((m) => {
                        const colors = PHOTOGRAPHER_COLORS[m.id];
                        const active =
                            filterPhotographer === "all" ||
                            filterPhotographer === m.id;
                        return (
                            <button
                                key={m.id}
                                onClick={() =>
                                    setFilterPhotographer(
                                        filterPhotographer === m.id ? "all" : m.id,
                                    )
                                }
                                className={[
                                    "flex items-center gap-1.5 px-2.5 py-1.5 rounded-full border text-xs font-medium transition-all",
                                    active
                                        ? colors.light + " " + colors.text
                                        : "border-border text-muted-foreground bg-card opacity-40",
                                ].join(" ")}
                            >
                <span
                    className={[
                        "w-2 h-2 rounded-full shrink-0",
                        colors.bg,
                    ].join(" ")}
                />
                                {m.name.split(" ")[0]}
                            </button>
                        );
                    })}
                </div>
            </div>

            <div className="flex gap-5 items-start">
                {/* Calendar grid */}
                <div className="flex-1 border border-border rounded-xl overflow-hidden bg-card">
                    {/* Day headers */}
                    <div className="grid grid-cols-7 border-b border-border bg-muted">
                        {[
                            "Mon",
                            "Tue",
                            "Wed",
                            "Thu",
                            "Fri",
                            "Sat",
                            "Sun",
                        ].map((d) => (
                            <div
                                key={d}
                                className="py-2.5 text-center text-[10px] tracking-widest uppercase text-muted-foreground border-r last:border-r-0 border-border"
                                style={mono}
                            >
                                {d}
                            </div>
                        ))}
                    </div>

                    {Array.from({ length: cells.length / 7 }, (_, wi) => (
                        <div
                            key={wi}
                            className="grid grid-cols-7 border-b last:border-b-0 border-border"
                        >
                            {cells
                                .slice(wi * 7, wi * 7 + 7)
                                .map((day, di) => {
                                    const appts = day ? apptsByDay(day) : [];
                                    const isToday =
                                        day === today.getDate() &&
                                        month === today.getMonth() &&
                                        year === today.getFullYear();
                                    return (
                                        <div
                                            key={di}
                                            className={[
                                                "min-h-[110px] px-1.5 pt-2 pb-1.5 border-r last:border-r-0 border-border flex flex-col gap-1",
                                                !day ? "bg-muted/20" : "",
                                            ].join(" ")}
                                        >
                                            {day && (
                                                <span
                                                    className={[
                                                        "text-xs w-6 h-6 flex items-center justify-center rounded-full self-end mb-0.5 shrink-0",
                                                        isToday
                                                            ? "bg-primary text-primary-foreground font-semibold"
                                                            : "text-muted-foreground",
                                                    ].join(" ")}
                                                    style={mono}
                                                >
                          {day}
                        </span>
                                            )}
                                            {appts.map((a) => {
                                                const colors =
                                                    PHOTOGRAPHER_COLORS[a.photographerId];
                                                const endTime = addHours(
                                                    a.time,
                                                    a.durationHours,
                                                );
                                                const isSelected =
                                                    selectedAppt === a.id;
                                                return (
                                                    <button
                                                        key={a.id}
                                                        onClick={() =>
                                                            setSelectedAppt(
                                                                isSelected ? null : a.id,
                                                            )
                                                        }
                                                        className={[
                                                            "w-full text-left rounded-lg px-2 py-1.5 border text-left transition-all",
                                                            colors.light,
                                                            colors.text,
                                                            isSelected
                                                                ? "ring-2 ring-offset-1 shadow-md"
                                                                : "hover:shadow-sm hover:-translate-y-px",
                                                        ].join(" ")}
                                                        style={
                                                            isSelected
                                                                ? { ringColor: colors.dot }
                                                                : undefined
                                                        }
                                                    >
                                                        {/* Time range */}
                                                        <p
                                                            className="text-[10px] font-semibold leading-none mb-1 opacity-80"
                                                            style={mono}
                                                        >
                                                            {a.time}–{endTime}
                                                        </p>
                                                        {/* Client */}
                                                        <p className="text-[11px] font-medium truncate leading-tight">
                                                            {a.client.name.split(" ")[0]}
                                                        </p>
                                                        {/* Location */}
                                                        <p className="text-[10px] truncate opacity-70 leading-tight">
                                                            📍 {a.location}
                                                        </p>
                                                    </button>
                                                );
                                            })}
                                        </div>
                                    );
                                })}
                        </div>
                    ))}
                </div>

                {/* Detail panel */}
                <div className="w-64 shrink-0">
                    {selected &&
                    selectedColors &&
                    selectedPhotographer ? (
                        <div
                            className={[
                                "border rounded-xl overflow-hidden",
                                selectedColors.light,
                            ].join(" ")}
                        >
                            <div
                                className={[
                                    "px-4 py-3 border-b flex items-center justify-between",
                                    selectedColors.light,
                                ].join(" ")}
                                style={{ borderColor: "var(--border)" }}
                            >
                <span
                    className={[
                        "text-xs font-semibold tracking-wide uppercase",
                        selectedColors.text,
                    ].join(" ")}
                    style={mono}
                >
                  Appointment
                </span>
                                <button
                                    onClick={() => setSelectedAppt(null)}
                                    className="text-muted-foreground hover:text-foreground transition-colors"
                                >
                                    <X size={13} />
                                </button>
                            </div>
                            <div className="px-4 py-4 bg-card flex flex-col gap-4">
                                {/* Date & time */}
                                <div>
                                    <p
                                        className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-1"
                                        style={mono}
                                    >
                                        Date & Time
                                    </p>
                                    <p className="text-sm font-semibold text-foreground">
                                        {new Date(
                                            selected.date + "T12:00:00",
                                        ).toLocaleDateString("en-GB", {
                                            weekday: "long",
                                            day: "numeric",
                                            month: "long",
                                        })}
                                    </p>
                                    <p
                                        className="text-xs text-muted-foreground mt-0.5"
                                        style={mono}
                                    >
                                        {selected.time} →{" "}
                                        {addHours(
                                            selected.time,
                                            selected.durationHours,
                                        )}{" "}
                                        · {selected.durationHours}h
                                    </p>
                                </div>
                                {/* Location */}
                                <div>
                                    <p
                                        className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-1"
                                        style={mono}
                                    >
                                        Location
                                    </p>
                                    <p className="text-sm text-foreground">
                                        📍 {selected.location}
                                    </p>
                                </div>
                                {/* Client */}
                                <div>
                                    <p
                                        className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-1"
                                        style={mono}
                                    >
                                        Client
                                    </p>
                                    <p className="text-sm font-medium text-foreground">
                                        {selected.client.name}
                                    </p>
                                    <p className="text-xs text-muted-foreground">
                                        {selected.client.email}
                                    </p>
                                    <p
                                        className="text-xs text-muted-foreground"
                                        style={mono}
                                    >
                                        {selected.client.social}
                                    </p>
                                </div>
                                {/* Package */}
                                <div>
                                    <p
                                        className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-1"
                                        style={mono}
                                    >
                                        Package
                                    </p>
                                    <p className="text-sm text-foreground">
                                        {selected.packageName} ·{" "}
                                        {selected.categoryName}
                                    </p>
                                    <div className="flex items-center gap-1.5 text-xs text-muted-foreground mt-0.5">
                                        {STYLE_ICONS[selected.info.style]}
                                        <span className="capitalize">
                      {selected.info.style} ·{" "}
                                            {selected.info.persons} person
                                            {selected.info.persons > 1 ? "s" : ""}
                    </span>
                                    </div>
                                </div>
                                {/* Photographer */}
                                <div>
                                    <p
                                        className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-1"
                                        style={mono}
                                    >
                                        Photographer
                                    </p>
                                    <div className="flex items-center gap-2">
                    <span
                        className={[
                            "w-2.5 h-2.5 rounded-full shrink-0",
                            selectedColors.bg,
                        ].join(" ")}
                    />
                                        <p
                                            className={[
                                                "text-sm font-medium",
                                                selectedColors.text,
                                            ].join(" ")}
                                        >
                                            {selectedPhotographer.name}
                                        </p>
                                    </div>
                                </div>
                                {/* Notes */}
                                {selected.notes && (
                                    <div>
                                        <p
                                            className="text-[10px] tracking-[0.15em] uppercase text-muted-foreground mb-1"
                                            style={mono}
                                        >
                                            Notes
                                        </p>
                                        <p className="text-xs text-foreground leading-relaxed italic">
                                            {selected.notes}
                                        </p>
                                    </div>
                                )}
                            </div>
                        </div>
                    ) : (
                        <div className="border border-border border-dashed rounded-xl p-6 text-center">
                            <p
                                className="text-xs text-muted-foreground"
                                style={mono}
                            >
                                Click an appointment{"\n"}to see details
                            </p>
                        </div>
                    )}
                </div>
            </div>
        </div>
    );
}

// ─── Root with nav ────────────────────────────────────────────────────────────

type Page =
    "pricing" | "commissions" | "appointments" | "calendar";

const navItems: { id: Page; label: string }[] = [
    { id: "pricing", label: "Packages & Pricing" },
    { id: "commissions", label: "Team & Commissions" },
    { id: "appointments", label: "Appointments" },
    { id: "calendar", label: "Calendar" },
];

export default function App() {
    const [page, setPage] = useState<Page>("appointments");

    return (
        <div
            className="min-h-screen bg-background text-foreground"
            style={{ fontFamily: "'Inter', sans-serif" }}
        >
            {/* Top nav */}
            <nav className="sticky top-0 z-10 bg-card border-b border-border">
                <div className="max-w-6xl mx-auto px-8 flex items-center gap-1 h-12">
          <span className="text-sm font-semibold text-foreground mr-6 tracking-tight">
            Studio
          </span>
                    {navItems.map((item) => (
                        <button
                            key={item.id}
                            onClick={() => setPage(item.id)}
                            className={[
                                "px-3 py-1.5 rounded-md text-sm transition-colors",
                                page === item.id
                                    ? "bg-primary text-primary-foreground font-medium"
                                    : "text-muted-foreground hover:text-foreground hover:bg-secondary",
                            ].join(" ")}
                        >
                            {item.label}
                        </button>
                    ))}
                </div>
            </nav>

            {/* Page content */}
            <main className="max-w-6xl mx-auto px-8 py-10">
                {page === "pricing" && <PricingPage />}
                {page === "commissions" && <CommissionsPage />}
                {page === "appointments" && <AppointmentsPage />}
                {page === "calendar" && <CalendarPage />}
            </main>
        </div>
    );
}