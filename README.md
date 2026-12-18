# Splunk bootstrap

A shell script that installs a Splunk Universal Forwarder on a new host and adds a small bootstrap app with its basic configuration, so the forwarder can start reporting to your deployment server and indexers.

## What the script does

1. Exits if a forwarder is already installed in `INSTALL_DIR`. The script is for new installs only.
2. Downloads the forwarder package from `WGET_URL`.
3. Extracts it to `INSTALL_DIR`.
4. Unpacks the `zzBootStrap` app, embedded in the script as a base64 tarball, into `etc/apps`.
5. Sets a temporary admin password with `user-seed.conf`.
6. Starts the forwarder and enables boot-start.
7. Removes the downloaded package.

## Configure

Edit the variables at the top of `bootstrap.sh`:

| Variable | Purpose |
|---|---|
| `WGET_URL` | Download link for the forwarder package for your platform. The default is forwarder 9.1.0.1 for macOS. |
| `INSTALL_DIR` | Install path, without `splunkforwarder` at the end |
| `TEMP_DIR` | Where the package is downloaded |
| `SPLUNK_TEMPADMINPASS` | Temporary admin password. Change it after the install. |

Then edit the files in `zzBootStrap/local` for your environment:

- `deploymentclient.conf`: your deployment server
- `outputs.conf`: your indexers
- `server.conf`: the server name pattern

## Rebuild the embedded app

After changing `zzBootStrap`, create a new base64 blob and replace the one in `bootstrap.sh`:

```
tar -zc zzBootStrap/ | base64
```

On macOS, run `export COPYFILE_DISABLE=1` first, so Finder metadata files (`._*` and `.DS_Store`) are left out of the archive.

## Run

```
sudo bash bootstrap.sh
```

## License

Apache 2.0, see [LICENSE](LICENSE).
