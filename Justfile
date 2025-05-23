export concurrently_colors := "blue,green,yellow,magenta,cyan,white"

help:
    just --list

dev:
    npm run dev



all:
    concurrently \
    --names "test,lint" \
    --prefix-colors ${concurrently_colors} \
        "just test" \
        "just lint"
