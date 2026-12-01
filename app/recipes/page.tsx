"use client";

import { Search, X, RotateCcw, Utensils, Plus } from "lucide-react";
import { useMemo, useState, useEffect } from "react";
import Link from "next/link";

import { RecipeCard } from "@/components/RecipeCard";
import { SiteChrome } from "@/components/SiteChrome";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { RECIPE_CATEGORIES, type Recipe } from "@/data/recipes";
import { categoryLabel, useLanguage } from "@/lib/i18n";
import { createClient } from "@/utils/supabase/client";
import { mapEntryToRecipe, type EntryRow } from "@/utils/entries";

const PER_PAGE = 6;

export default function RecipesPage() {
  const { t } = useLanguage();
  const [recipesList, setRecipesList] = useState<Recipe[]>([]);
  const [loading, setLoading] = useState(true);

  const [searchQuery, setSearchQuery] = useState("");
  const [selectedCategory, setSelectedCategory] = useState<string>("All");
  const [page, setPage] = useState(1);

  useEffect(() => {
    async function fetchEntries() {
      try {
        setLoading(true);
        const supabase = createClient();
        const { data, error } = await supabase
          .from("entries")
          .select("*")
          //where is published-only enforced
          .eq("status", "published")
          .order("created_at", { ascending: false });

        if (error) {
          console.error("Error fetching entries:", error);
          setRecipesList([]);
        } else if (data) {
          setRecipesList(data.map((row: EntryRow) => mapEntryToRecipe(row)));
        }
      } catch (err) {
        console.error("Failed to fetch entries:", err);
        setRecipesList([]);
      } finally {
        setLoading(false);
      }
    }

    fetchEntries();
  }, []);

  const categories = ["All", ...RECIPE_CATEGORIES];

  //filter recipe
  const filteredRecipes = useMemo(() => {
    return recipesList.filter((r) => {
      const matchesCategory =
        selectedCategory === "All" || r.category === selectedCategory;

      // Search real stored content only. `note` is a generated description,
      // not data, so it is no longer searched; the English ingredient
      // translation is, so an English query still finds Khmer entries.
      const q = searchQuery.trim().toLowerCase();
      const matchesQuery =
        !q ||
        r.name.toLowerCase().includes(q) ||
        r.khmer.toLowerCase().includes(q) ||
        (r.source ?? "").toLowerCase().includes(q) ||
        (r.sourceEn ?? "").toLowerCase().includes(q) ||
        r.category.toLowerCase().includes(q) ||
        r.ingredients.some((ing) => ing.toLowerCase().includes(q)) ||
        (r.ingredientsEn ?? []).some((ing) => ing.toLowerCase().includes(q));

      return matchesCategory && matchesQuery;
    });
  }, [recipesList, searchQuery, selectedCategory]);

  //dsiplay
  const totalPages = Math.ceil(filteredRecipes.length / PER_PAGE);
  const safePage = Math.min(page, Math.max(1, totalPages));
  const shown = filteredRecipes.slice(
    (safePage - 1) * PER_PAGE,
    safePage * PER_PAGE,
  );

  const handleSearchChange = (val: string) => {
    setSearchQuery(val);
    setPage(1);
  };

  const handleCategoryChange = (cat: string) => {
    setSelectedCategory(cat);
    setPage(1);
  };

  const handleReset = () => {
    setSearchQuery("");
    setSelectedCategory("All");
    setPage(1);
  };

  const handlePageChange = (newPage: number) => {
    setPage(newPage);
  };

  return (
    <SiteChrome>
      <div className="mx-auto w-full max-w-5xl px-5 py-12">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="text-xs uppercase tracking-[0.3em] text-muted-foreground">
              {t("recipes.kicker")}
            </p>
            <h1 className="mt-2 font-display text-3xl text-primary sm:text-4xl">
              {t("recipes.title")}
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-relaxed text-muted-foreground">
              {t("recipes.intro")}
            </p>
          </div>
          <Link
            href="/contribute"
            className="inline-flex items-center gap-2 rounded-sm bg-primary px-4 py-2.5 text-xs uppercase tracking-[0.2em] text-primary-foreground transition-colors hover:bg-primary/90 shrink-0"
          >
            <Plus className="h-4 w-4" />
            <span>{t("recipes.contributeCta")}</span>
          </Link>
        </div>

        {/* search */}
        <div className="mt-8 flex flex-col gap-5 border-y border-border py-6">
          <div className="relative w-full max-w-md">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
            <Input
              type="text"
              placeholder={t("recipes.searchPlaceholder")}
              value={searchQuery}
              onChange={(e) => handleSearchChange(e.target.value)}
              className="pl-9 pr-9 text-sm"
            />
            {searchQuery && (
              <button
                type="button"
                onClick={() => handleSearchChange("")}
                className="absolute right-3 top-1/2 -translate-y-1/2 text-muted-foreground transition-colors hover:text-foreground"
                aria-label={t("recipes.clearSearch")}
              >
                <X className="h-4 w-4" />
              </button>
            )}
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <span className="mr-1 text-xs font-medium uppercase tracking-wider text-muted-foreground">
              {t("recipes.categoryLabel")}
            </span>
            {categories.map((cat) => {
              const isActive = selectedCategory === cat;
              return (
                <button
                  key={cat}
                  type="button"
                  onClick={() => handleCategoryChange(cat)}
                  className={`flex min-h-8 items-center rounded-full px-3.5 text-xs transition-colors ${
                    isActive
                      ? "bg-primary font-medium text-primary-foreground"
                      : "bg-secondary text-secondary-foreground hover:bg-secondary/80"
                  }`}
                >
                  {cat === "All"
                    ? t("common.categoryAll")
                    : categoryLabel(t, cat)}
                </button>
              );
            })}
          </div>
        </div>

        {loading ? (
          <div className="mt-8 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {Array.from({ length: PER_PAGE }).map((_, i) => (
              <div
                key={i}
                className="animate-pulse rounded-sm border border-border bg-card p-5"
              >
                <div className="h-48 w-full rounded-sm bg-muted" />
                <div className="mt-4 h-4 w-1/3 rounded bg-muted" />
                <div className="mt-2 h-6 w-2/3 rounded bg-muted" />
                <div className="mt-3 h-10 w-full rounded bg-muted" />
              </div>
            ))}
          </div>
        ) : filteredRecipes.length > 0 ? (
          <>
            <div className="mt-8 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
              {shown.map((r) => (
                <RecipeCard key={r.id} recipe={r} />
              ))}
            </div>

            {totalPages > 1 && (
              <nav
                aria-label={t("recipes.pagination")}
                className="mt-12 flex items-center justify-center gap-3 border-t border-border pt-8"
              >
                <button
                  type="button"
                  onClick={() => handlePageChange(Math.max(1, safePage - 1))}
                  disabled={safePage === 1}
                  className="rounded-sm border border-border px-4 py-2 text-xs uppercase tracking-[0.2em] text-muted-foreground transition-colors hover:text-primary disabled:opacity-40"
                >
                  {t("recipes.prev")}
                </button>

                {Array.from({ length: totalPages }, (_, i) => i + 1).map(
                  (n) => (
                    <button
                      key={n}
                      type="button"
                      onClick={() => handlePageChange(n)}
                      aria-current={safePage === n ? "page" : undefined}
                      className={
                        safePage === n
                          ? "h-10 w-10 rounded-sm border border-primary bg-primary font-display text-primary-foreground"
                          : "h-10 w-10 rounded-sm border border-border font-display text-muted-foreground transition-colors hover:text-primary"
                      }
                    >
                      {n}
                    </button>
                  ),
                )}

                <button
                  type="button"
                  onClick={() =>
                    handlePageChange(Math.min(totalPages, safePage + 1))
                  }
                  disabled={safePage === totalPages}
                  className="rounded-sm border border-border px-4 py-2 text-xs uppercase tracking-[0.2em] text-muted-foreground transition-colors hover:text-primary disabled:opacity-40"
                >
                  {t("recipes.next")}
                </button>
              </nav>
            )}

            <p className="mt-6 text-center text-xs uppercase tracking-[0.2em] text-muted-foreground">
              {totalPages > 1
                ? t("recipes.pageOf", { page: safePage, total: totalPages })
                : ""}
              {t("recipes.showing", {
                shown: shown.length,
                total: filteredRecipes.length,
              })}
              {filteredRecipes.length !== recipesList.length &&
                t("recipes.filteredFrom", { all: recipesList.length })}
            </p>
          </>
        ) : recipesList.length === 0 ? (
          <div className="mt-12 flex flex-col items-center justify-center rounded-sm border border-dashed border-border px-4 py-16 text-center">
            <div className="rounded-full bg-muted p-4 text-muted-foreground">
              <Utensils className="h-8 w-8" />
            </div>
            <h3 className="mt-4 font-display text-xl text-primary">
              {t("recipes.noDbTitle")}
            </h3>
            <p className="mt-2 max-w-sm text-sm text-muted-foreground">
              {t("recipes.noDbText")}
            </p>
          </div>
        ) : (
          <div className="mt-12 flex flex-col items-center justify-center rounded-sm border border-dashed border-border px-4 py-16 text-center">
            <div className="rounded-full bg-muted p-4 text-muted-foreground">
              <Search className="h-8 w-8" />
            </div>
            <h3 className="mt-4 font-display text-xl text-primary">
              {t("recipes.notFoundTitle")}
            </h3>
            <p className="mt-2 max-w-sm text-sm text-muted-foreground">
              {t("recipes.notFoundText", { query: searchQuery })}
            </p>
            <Button
              type="button"
              variant="outline"
              onClick={handleReset}
              className="mt-6 inline-flex items-center gap-2"
            >
              <RotateCcw className="h-4 w-4" />
              {t("recipes.resetFilters")}
            </Button>
          </div>
        )}
      </div>
    </SiteChrome>
  );
}
