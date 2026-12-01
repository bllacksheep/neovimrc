## personal dev env
This is written for me, it's my personal portable dev environment, so not expecting reuse.

quick start, tested on 
```
# nvim nightly linked with glibc 2.32||33||34 linux 2024+ supported
# ansible 2.22.x best experience
NVIM v0.12.6 or nightly
KICKSTART uses my fork
```
re-run for clean install
```
curl https://raw.githubusercontent.com/bllacksheep/neovimrc/main/bootstrap.sh | bash
```
### scratchpad note
- custom scratch function for lightweight go interpreter <leader>r 
- custom scratch function for lua despite the underlying filetype <leader>ll
- `n<leader>.` where n is 2 for new scratch (reused by default due to hash)

copy terminfo to lima vms as needed
```
infocmp -A /Applications/Ghostty.app/Contents/Resources/terminfo -x xterm-ghostty | limactl shell <name> tic -x -
```
deploy nvim-nightly bypasses agressive version check used in upgrade check.
```
ansible-playbook -c local -i 'localhost,' main.yaml -u $(whoami) --tags nvim,nightly,kickstart,bypassversioncheck,go
```
ghostty shaders are tweaked for mac os, defaults used for linux.

## portable env

run in container (ignore for now)
```bash
# mount tmp 
nnn() { podman run -it --rm -v $PWD/$1:/tmp/$1 docker.io/maclighiche/dev-arm64:latest /bin/bash -c "nvim /tmp/$1"; }
# mount certificates if required
function nnn()
{
  CONTAINER_RUNTIME=podman
  local_certs=$HOME/.certs
  remote_certs=/usr/local/share/ca-certificates
  image=docker.io/maclighiche/dev-amd64:latest
  ssh=$HOME/.ssh

  local_workspace="$1"
  remote_workspace="/tmp/dev/$(basename $1)"

  if [ "$1" = "." ]; then
  	remote_workspace="/tmp/dev/$(basename $PWD)"
  fi

  if [ "$local_workspace" = "update" ]; then
    $CONTAINER_RUNTIME pull ${image}
    ext=$?
    return $ext
  fi

  if [[ "$local_workspace" =~ ^"r:" ]]; then
    local_workspace=$(echo $local_workspace | tr -d 'r:')
    # no need to pass leading /
    remote_workspace="oil-ssh://user@ip/pathifrequired/$local_workspace"
    $CONTAINER_RUNTIME run -it --rm \
	  -v $local_certs:$remote_certs:Z \
	  -v $ssh:/root/.ssh:Z \
	  $image /bin/bash -c "update-ca-certificates && nvim $remote_workspace";
    ext=$?
    return $ext
  fi

  echo mounting $local_workspace to $remote_workspace
  $CONTAINER_RUNTIME run -it --rm \
	  -v $local_workspace:$remote_workspace:Z \
	  -v $local_certs:$remote_certs:Z \
	  -v $ssh:/root/.ssh:Z \
	  $image /bin/bash -c "update-ca-certificates && nvim $remote_workspace";
  ext=$?
  return $ext
}
```
usage
```console
# current dir local files
nnn .
# file
nnn main.c
# remote directory "dir" (oil-ssh inside if needed)
nnn r:dev
```
to push container environments with qemu based lima, `qemu-user-static` package required for multi-target compilation
```console
sudo apt install podman buildah qemu-user-static
podman login docker.io
# builds for amd64 and arm64
make all VERSION=vx.y.z
make push VERSION=vx.y.z
```
