# roboshop-helm-v1

Helm charts for the Roboshop Kubernetes manifests. Application services share one chart, `roboshop`. Each install is a separate release, and the values file you pass selects the app.

| Chart | What it installs |
| --- | --- |
| `roboshop` | one app per release: frontend, catalogue, user, cart, shipping, payment, ratings, orders, notification |
| `db` | mongodb, mysql, redis, rabbitmq |

Service names stay `mysql`, `cart`, `frontend`, and so on. The apps call each other by those names, so a chart does not prefix them with the release name.

## Environments

Each environment is a directory of values files, one file per component:

```
env-dev/
  common.yaml          # namespace, image registry, shared settings
  cart.yaml            # values passed when the release is cart
  catalogue.yaml
  ...
```

Pass `common.yaml` together with that component's file. Database values still use a `components.<name>` key because mysql, mongodb, redis, and rabbitmq share the `db` chart.

To add an environment, copy the directory and change what differs (namespace, image tags, replicas, passwords, service type):

```bash
cp -R env-dev env-qa
make app appname=cart ENV=qa
```

## Install one app

```bash
make app appname=cart
```

That installs one release named `cart` from the `roboshop` chart, using `env-dev/common.yaml` and `env-dev/cart.yaml`. `ENV` selects the directory (`ENV=qa` uses `env-qa/cart.yaml`).

The same command by hand:

```bash
helm upgrade --install cart ./roboshop \
  --namespace roboshop \
  --create-namespace \
  -f env-dev/common.yaml \
  -f env-dev/cart.yaml
```

Catalogue is the same chart with a different file: `-f env-dev/catalogue.yaml` and release name `catalogue`. The other apps follow that pattern.

## Install everything

`make install ENV=dev` installs the `db` release first, then one release per app. `make` with no target lists the commands.

```bash
make template ENV=dev
make lint ENV=dev
make uninstall ENV=dev
```

`./install.sh dev` and `./install.sh dev template` call `make install` and `make template`.

Application images are `imageRegistry` from `common.yaml` plus `image.name` and `image.tag` in the component file. Database images set `image.repository` directly (`mysql`, `mongo`, `redis`, `rabbitmq`). For a private registry, set `imagePullSecrets` in `common.yaml`.

Set `enabled: false` in a component file to render that chart with no resources.
