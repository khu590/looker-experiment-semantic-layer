import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import validate_lookml as v


def test_project_is_clean():
    assert v.check() == []


def test_dimension_group_expands_timeframes():
    views = v.load_views()
    assert "first_exposure_date" in v.field_names(views["experiment_users"])


def test_bad_dashboard_field_is_caught(tmp_path):
    root = tmp_path / "lookml"
    shutil.copytree(v.ROOT, root)
    dash = root / "dashboards" / "experiment_readout.dashboard.lookml"
    dash.write_text(dash.read_text().replace("experiment_users.conversion_rate]", "experiment_users.cvr]", 1))
    assert any("cvr" in p for p in v.check(root))


def test_bad_sql_reference_is_caught(tmp_path):
    root = tmp_path / "lookml"
    shutil.copytree(v.ROOT, root)
    view = root / "views" / "experiment_users.view.lkml"
    view.write_text(view.read_text().replace("${converted_users}", "${converted}"))
    assert any("${converted}" in p for p in v.check(root))
