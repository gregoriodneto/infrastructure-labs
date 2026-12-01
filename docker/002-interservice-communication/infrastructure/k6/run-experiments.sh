#!/bin/bash

cd "$(dirname "$0")/../.." || exit 1

mkdir -p infrastructure/k6/results

run_test() {
    name=$1
    replicas=$2
    vus=$3
    duration=$4

    echo "Running experiment $name"

    docker compose up -d --scale order=$replicas --wait || return 1

    sleep 10

    if [ "$name" = "f" ]; then
        container=$(docker compose ps -q order | tail -n 1)

        (
            sleep 30
            echo "Stopping replica: $container"
            docker stop "$container"
        ) &
    fi

    docker compose run --rm --no-deps \
        -e VUS=$vus \
        -e DURATION=$duration \
        -e DELAY_MS=200 \
        k6 run \
        --summary-export=/scripts/results/experiment-$name.json \
        /scripts/load-test.js

    wait
}

docker compose --profile testing pull k6

run_test a    1        10  60s
run_test b    3        10  60s
run_test c    1        100 60s
run_test d    3        100 60s
run_test e    5        100 60s
run_test f    5        100 120s

docker compose up -d --scale order=5 --wait

echo "All experiments finished!"