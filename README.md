# Run [corsixth](https://corsixth.com/) in podman or docker container

* root account not involved

# Why

* Game binary isolation from the host OS
* Easily turn off network access


# Run

If you have podman:

```bash
make build
make run
```

If you prefer docker:

```bash
make build DOCKER=docker
make run DOCKER=docker
```

We are forwarding X11 session and PulseAudio into the container, this is the reason why only Linux distributions are currently supported.

# Expose original game assets into the container, read [prerequisite data](https://github.com/CorsixTH/CorsixTH/wiki/Getting-Started#2-prerequisite-data) by corsix team to learn more about this step

Unpack your game assets into `docker_files/theme_hospital` or adjust `HOST_PATH_TO_THEME_HOSPITAL_ASSETS` in `.makerc` to point at directory with your assets

# Thanks

People maintaining corsixth
* https://corsixth.com/

People maintaining ArchLinux:
* https://archlinux.org/

Great teams building products I love:
* https://podman.io/

Many other giants
