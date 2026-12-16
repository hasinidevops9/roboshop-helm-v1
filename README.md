# roboshop-helm-v1

Helm charts for the RoboShop manifests in `roboshop-kubernetes-v1`.

- `charts/roboshop-db` installs MongoDB and MySQL as one release.
- `charts/roboshop` is the only application chart. Cart, catalogue, user, frontend, shipping, payment, ratings, orders, notification, Redis, and RabbitMQ are templates in that chart.
- `env-dev/` holds one values file per component. Copy it to `env-qa/` (or another name) and pass `ENV=qa`.

Each application is its own Helm release, named `roboshop-<env>-<component>` (for example `roboshop-dev-cart`). The database release is `roboshop-<env>-db`. The namespace is `roboshop`.

```bash
make install-db ENV=dev
make install-app ENV=dev
make install ENV=dev
make app appname=cart ENV=dev
make template-cart ENV=dev
make template ENV=dev
make lint ENV=dev
make uninstall ENV=dev
```

`make app` passes only `env-<ENV>/<appname>.yaml`, so the rendered release contains that component. `make install-app` installs every application as its own release. `make install` runs `install-db` first, then `install-app`. These install and uninstall targets talk to the cluster. `make lint` and `make template` do not.
