# Oocyte Explorer on Shiny Server

Build from the repository root with rootful Podman. The production image contains
the app, data, R and libraries. It uses no host R installation or bind mounts.
The root Containerfile is for RStudio development.

```sh
sudo podman build --layers -f deploy/Containerfile -t localhost/oocyte:candidate .
sudo podman run -d --name oocyte-test -p 127.0.0.1:3840:3838 localhost/oocyte:candidate
curl --fail --retry 5 --retry-connrefused http://127.0.0.1:3840/ | grep 'Oocyte Splicing Explorer'
```

The build checks startup, data and filter counts. Before promotion, test the
candidate in a browser via an SSH tunnel to port 3840. Check the three counts,
change filters in a second session and try a download. Stop the test container
with `sudo podman stop oocyte-test && sudo podman rm oocyte-test` after testing.

For the first deployment, install `deploy/oocyte.container` in
`/etc/containers/systemd/` and run `sudo systemctl daemon-reload`.
The Quadlet starts at boot and checks the app over HTTP every five minutes.
After three consecutive failures systemd restarts the container. Check status
with `sudo podman ps` and logs with `sudo journalctl -u oocyte`.

For upgrades, keep the previous image before promoting the tested candidate.
Skip the first line on initial installation.

```sh
sudo podman tag localhost/oocyte:production localhost/oocyte:previous
sudo podman tag localhost/oocyte:candidate localhost/oocyte:production
sudo systemctl restart oocyte
curl --fail --retry 5 --retry-connrefused http://127.0.0.1:3839/ | grep 'Oocyte Splicing Explorer'
```

On first installation, point the nginx WebSocket proxy at
`http://127.0.0.1:3839/` only after that check passes. Test the nginx
configuration before reloading. Recheck the public URL. To roll back,
tag `localhost/oocyte:previous` as `localhost/oocyte:production` and restart
`oocyte`. A restart disconnects active sessions.

Rebuild and retest for security updates. When upgrading R, review the base digest,
Ubuntu codename, CRAN snapshot and Bioconductor release together. Keep the last
working image until the replacement passes the browser checks.
