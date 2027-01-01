# External IP assets

The LibreLane configuration expects the SG13G2 bondpad macro supplied by the
official IHP full-chip template:

`sg13g2_bondpad_70x70_novias`

Provision its GDS and LEF views at:

```
asic/ihp_sg13g2/ip/sg13g2_bondpad_70x70_novias/gds/bondpad_70x70_novias.gds
asic/ihp_sg13g2/ip/sg13g2_bondpad_70x70_novias/lef/bondpad_70x70_novias.lef
```

From the repository root, one way to obtain the files is:

```bash
git clone --depth 1 https://github.com/IHP-GmbH/ihp-sg13-librelane-template.git /tmp/ihp-sg13-template
mkdir -p asic/ihp_sg13g2/ip
cp -a /tmp/ihp-sg13-template/ip/sg13g2_bondpad_70x70_novias asic/ihp_sg13g2/ip/
```

Keep upstream license/provenance with redistributed assets. The GDS file is a
binary layout view; do not recreate it from text. The complete PDK checkout is
also external and must not be committed to this repository.
