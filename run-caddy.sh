podman run \
    --rm \
    -p 3000:80 \
    -v $PWD/test/conf:/etc/caddy \
    caddy
