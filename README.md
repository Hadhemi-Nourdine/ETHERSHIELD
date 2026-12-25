# EtherShield

Laboratoire de securite Ethereum. Les contrats de `src/vulnerable/` sont volontairement
vulnerables : usage local uniquement, aucune cle privee reelle.

| Vulnerabilite | Vulnerable | Corrige |
|---|---|---|
| Reentrancy | VulnerableVault | SecureVault, SecureVaultOZ |
| Access Control | VulnerableAccessControl | SecureAccessControl, SecureRoles |
| tx.origin | TxOriginVulnerable | SecureTxOrigin |
| Signature Replay | SignatureReplayVulnerable | SecureSignatureReplay |
| Front-running | FrontRunningVulnerable | CommitRevealAuction |
| Denial of Service | DoSVulnerable | SecureDoS |

## Reproduire

```shell
git submodule update --init --recursive
forge build
forge test -vv
```

## Deployer sur Anvil

```shell
anvil                      # terminal 1
forge script script/Deploy.s.sol:Deploy --rpc-url http://127.0.0.1:8545 \
  --broadcast --unlocked --sender 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266   # terminal 2
```

## Audit

```shell
slither src/<dossier>/<Contrat>.sol 2>&1
```

Rapport : [docs/RAPPORT_AUDIT.md](docs/RAPPORT_AUDIT.md). Preuves : `reports/`.

## Demonstration (pour chaque faille)

1. Montrer le contrat vulnerable et expliquer la cause.
2. Lancer le test d'exploitation : `forge test --match-path test/DoS.t.sol -vvv`
3. Montrer la correction, puis : `forge test --match-path test/SecureDoS.t.sol -vvv`
4. Presenter le resultat Slither et les limites.

Les tests Forge tournent dans leur propre EVM ; le script de deploiement montre les contrats sur Anvil.
