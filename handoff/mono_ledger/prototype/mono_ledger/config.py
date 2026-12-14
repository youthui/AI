import tomllib
from dataclasses import dataclass
from pathlib import Path


@dataclass
class Config:
    raw: dict
    base_dir: Path

    @property
    def data_dir(self) -> Path:
        d = self.base_dir / self.raw["paths"]["data_dir"]
        d.mkdir(parents=True, exist_ok=True)
        return d

    @property
    def db_path(self) -> Path:
        return self.data_dir / "ledger.sqlite3"

    @property
    def profile_dir(self) -> Path:
        return self.data_dir / "browser_profile"

    @property
    def snapshot_dir(self) -> Path:
        d = self.data_dir / "snapshots"
        d.mkdir(parents=True, exist_ok=True)
        return d

    @property
    def mf(self) -> dict:
        return self.raw["mf"]

    @property
    def selectors(self) -> dict:
        return self.raw["mf"]["selectors"]

    @property
    def mail(self) -> dict:
        return self.raw.get("mail", {"enabled": False})


def load(path: Path) -> Config:
    with open(path, "rb") as f:
        return Config(raw=tomllib.load(f), base_dir=path.resolve().parent)
