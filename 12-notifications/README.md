# 12 · Send Alerts and Receive Webhooks with Flux Notifications

Two things: **outbound alerts** to chat (Slack here; Teams, PagerDuty, Discord, generic webhooks work the same) and an
**inbound webhook** that makes Flux reconcile right after a push instead of waiting for the next poll.

Files in [`apps/notifications`](../apps/notifications): `provider.yaml` (where), `alert.yaml` (what), `receiver.yaml` (inbound).

## Check the API versions first

```bash
./12-notifications/check-api-versions.sh
```

The manifests use `v1beta3` for `Provider`/`Alert` and `v1` for `Receiver`, as in the guide (Flux 2.9). Adjust if your cluster differs.

## Outbound alerts to Slack

```bash
SLACK_WEBHOOK_URL=https://hooks.slack.com/services/XXX/YYY/ZZZ ./12-notifications/create-slack-secret.sh
./12-notifications/create-webhook-token.sh          # used by the Receiver below; note the token it prints
./scripts/activate.sh 12-notifications
kubectl get providers,alerts,receivers -n flux-system
```

`eventSeverity: error` for a quiet on-call channel, `info` for a deployment log. `eventSources` lists what to watch;
`name: "*"` matches every object of that kind in the namespace, and `namespace:` reaches other namespaces.

Test it: set a wrong `path` in `clusters/dev/webapp.yaml` (or any Kustomization), push, and watch the alert arrive.

## Commit status back to GitHub

[`examples/github-status-provider.yaml`](examples/github-status-provider.yaml): a second `Provider` posting the result of a
deployment as a commit status. Pair it with an `Alert` that lists the Kustomization as its source.

## Webhook receiver: instant sync

```bash
flux get receivers                       # shows the generated path: /hook/<hash>
kubectl get svc webhook-receiver -n flux-system
```

Publish the `webhook-receiver` Service through an Ingress or LoadBalancer (locally: `kubectl port-forward -n flux-system
svc/webhook-receiver 9292:80`). In your repository's settings add a webhook with that URL, content type `application/json`,
the token as the secret, and the `push` event. A push now reconciles the `GitRepository` and everything depending on it, so
you can lengthen the polling interval. Flux 2.9 also supports OIDC-secured generic Receivers that need no shared secret.

## Troubleshooting

- **No messages:** `kubectl describe alert on-call -n flux-system`, `flux logs --level=error`, and check the Secret key is named `address`.
- **Webhook doesn't trigger:** read the delivery log in your Git host. `404` = wrong path; `401`/`403` = token mismatch.
- **Too noisy:** tighten `eventSeverity` and list specific `eventSources`.

## Clean up

```bash
./scripts/deactivate.sh 12-notifications
kubectl delete secret slack-url webhook-token -n flux-system
```
