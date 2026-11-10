def print_title(title: str) -> None:
    width = max(60, len(title) + 4)
    print("\n" + "═" * width)
    print(f"  {title}")
    print("═" * width)


def print_result(rows, limit: int = 3) -> None:
    rows = list(rows)

    if not rows:
        print("  (пусто)")
        print("─" * 60)
        return

    shown = rows[:limit]
    total = len(rows)

    first = shown[0]
    if isinstance(first, dict):
        columns = list(first.keys())
        table_rows = [[str(item.get(col, "")) for col in columns] for item in shown]
    elif isinstance(first, str):
        columns = ["значение"]
        table_rows = [[item] for item in shown]
    elif hasattr(first, "__dataclass_fields__"):
        columns = list(first.__dataclass_fields__.keys())
        table_rows = [[str(getattr(item, col)) for col in columns] for item in shown]
    elif hasattr(first, "_fields"):
        columns = list(first._fields)
        table_rows = [[str(getattr(item, col, "")) for col in columns] for item in shown]

    elif hasattr(first, "__dict__"):
        columns = list(vars(first).keys())
        table_rows = [[str(getattr(item, col, "")) for col in columns] for item in shown]

    else:
        columns = ["значение"]
        table_rows = [[str(item)] for item in shown]

    widths = [
        max(len(str(col)), max(len(row[i]) for row in table_rows))
        for i, col in enumerate(columns)
    ]

    sep = "─" * (sum(widths) + 3 * (len(widths) - 1) + 2)

    header = " | ".join(str(col).ljust(widths[i]) for i, col in enumerate(columns))
    print("  " + header)
    print(sep)

    for row in table_rows:
        line = " | ".join(row[i].ljust(widths[i]) for i in range(len(columns)))
        print("  " + line)

    print(sep)
    if total > limit:
        print(f"  показано {limit} из {total}")
    else:
        print(f"  всего: {total}")
