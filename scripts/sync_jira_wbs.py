"""Đồng bộ idempotent toàn bộ WBS 8 Sprint (37 task lá) từ Excel lên Jira project CIN.

Chạy thủ công hoặc qua scheduled automation:
    python d:\\Github\\CineMate\\scripts\\sync_jira_wbs.py
    python d:\\Github\\CineMate\\scripts\\sync_jira_wbs.py --date 2026-12-21
    python d:\\Github\\CineMate\\scripts\\sync_jira_wbs.py --dry-run
"""

from __future__ import annotations

import argparse
import base64
from datetime import date, datetime
import json
from pathlib import Path
import re
import sys
import urllib.error
import urllib.request

import openpyxl

ROOT = Path(__file__).resolve().parent.parent
ENV_FILE = ROOT / ".env.jira"
WBS_EXCEL = ROOT / "submission" / "03_WBS_TienDo_ChiPhi_EVM" / "CineMate_WBS_CPM_Gantt_EVM.xlsx"
WBS_SHEET = "1_WBS_8Sprint_Dictionary"

# Mapping chuẩn trên Scrum board 2 (CIN board)
SPRINTS: dict[str, dict] = {
    "Sprint 1": {"id": 41, "name": "CIN Sprint 1", "start": "2026-11-17", "end": "2026-11-23"},
    "Sprint 2": {"id": 42, "name": "CIN Sprint 2", "start": "2026-11-24", "end": "2026-11-30"},
    "Sprint 3": {"id": 43, "name": "CIN Sprint 3", "start": "2026-12-01", "end": "2026-12-07"},
    "Sprint 4": {"id": 36, "name": "CIN Sprint 4", "start": "2026-12-08", "end": "2026-12-14"},
    "Sprint 5": {"id": 37, "name": "CIN Sprint 5", "start": "2026-12-15", "end": "2026-12-21"},
    "Sprint 6": {"id": 38, "name": "CIN Sprint 6", "start": "2026-12-22", "end": "2026-12-28"},
    "Sprint 7": {"id": 39, "name": "CIN Sprint 7", "start": "2026-12-29", "end": "2027-01-05"},
    "Sprint 8": {"id": 40, "name": "CIN Sprint 8", "start": "2027-01-06", "end": "2027-01-14"},
}

SPRINT_ORDER = [f"Sprint {i}" for i in range(1, 9)]

ASSIGNEES: dict[str, str] = {
    "Hoàng Trung Anh": "712020:7b145d0d-1c90-401f-9f1d-b2b62cf5aa42",
    "Mạc Thanh Tiến": "712020:e6ddcefa-196e-45ed-bfdc-b1dfcd0f886f",
    "Huỳnh Phát Lộc": "712020:3aa13345-65b8-49d5-94cb-f1c95112f8a4",
}

EPIC_BY_WBS: dict[str, str] = {
    **{w: "CIN-1" for w in ("1.1", "1.2", "1.3", "1.4", "1.6", "2.1", "2.3")},
    **{w: "CIN-2" for w in ("2.2", "2.4")},
    **{w: "CIN-3" for w in ("3.1", "4.1", "5.1")},
    **{w: "CIN-4" for w in ("1.5", "3.2", "4.2", "5.2", "6.2")},
    **{w: "CIN-5" for w in ("3.3", "4.3", "5.3", "6.3")},
    **{w: "CIN-6" for w in ("6.1", "6.4", "7.1", "7.2")},
    **{w: "CIN-7" for w in ("3.4", "4.4", "5.4", "7.3", "7.4", "7.5", "8.1", "8.2", "8.3", "8.4", "8.5", "8.6")},
}

# Tái sử dụng các key Jira cũ để giữ nguyên lịch sử board
LEGACY_KEYS: dict[str, str] = {
    "1.3": "CIN-9",
    "1.2": "CIN-10",
    "2.1": "CIN-11",
    "2.2": "CIN-12",
    "1.5": "CIN-13",
    "3.1": "CIN-14",
    "4.1": "CIN-15",
    "4.2": "CIN-16",
    "3.2": "CIN-18",
    "4.3": "CIN-19",
    "5.3": "CIN-20",
    "6.1": "CIN-21",
    "5.1": "CIN-22",
    "6.3": "CIN-23",
    "7.1": "CIN-24",
    "8.1": "CIN-25",
    "4.4": "CIN-28",
    "5.2": "CIN-29",
    "5.4": "CIN-30",
    "6.2": "CIN-31",
    "7.5": "CIN-32",
    "8.3": "CIN-33",
}

EXTRA_ISSUES: list[dict] = [
    {
        "key": "CIN-17",
        "start": "2026-12-02",
        "end": "2026-12-04",
        "assignee": "Hoàng Trung Anh",
        "parent": "CIN-3",
        "sprint": "Sprint 3",
    },
    {
        "key": "CIN-26",
        "start": "2026-12-02",
        "end": "2026-12-03",
        "assignee": "Mạc Thanh Tiến",
        "parent": "CIN-4",
        "sprint": "Sprint 3",
    },
    {
        "key": "CIN-27",
        "start": "2026-12-09",
        "end": "2026-12-11",
        "assignee": "Mạc Thanh Tiến",
        "parent": "CIN-4",
        "sprint": "Sprint 4",
    },
]

TRANSITION_IDS = {"To Do": "11", "In Progress": "21", "Done": "51"}
START_DATE_FIELD = "customfield_10015"
SPRINT_FIELD = "customfield_10020"


def load_env(path: Path) -> dict[str, str]:
    env: dict[str, str] = {}
    if not path.exists():
        raise FileNotFoundError(f"Thiếu file cấu hình Jira: {path}")
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        env[k.strip()] = v.strip()
    return env


def parse_vn_date(val) -> date:
    if isinstance(val, datetime):
        return val.date()
    if isinstance(val, date):
        return val
    return datetime.strptime(str(val).strip(), "%d/%m/%Y").date()


def read_wbs_tasks(excel_path: Path) -> list[dict]:
    wb = openpyxl.load_workbook(excel_path, data_only=True)
    ws = wb[WBS_SHEET]
    tasks: list[dict] = []
    for r in range(6, ws.max_row + 1):
        code = ws.cell(r, 2).value
        sprint = ws.cell(r, 3).value
        title = ws.cell(r, 4).value
        start_raw = ws.cell(r, 6).value
        end_raw = ws.cell(r, 7).value
        owner = ws.cell(r, 9).value
        if code is None or sprint is None or owner in (None, "Milestone", "Hạ tầng"):
            continue
        code_s = str(code).strip()
        if not re.fullmatch(r"\d+\.\d+", code_s):
            continue
        if str(start_raw).strip() in ("", "—", "None"):
            continue
        owner_s = str(owner).strip()
        tasks.append(
            {
                "wbs": code_s,
                "sprint": str(sprint).strip(),
                "title": str(title).strip(),
                "summary": f"[{code_s}] {str(title).strip()}",
                "start": parse_vn_date(start_raw).isoformat(),
                "end": parse_vn_date(end_raw).isoformat(),
                "owner": owner_s,
                "parent": EPIC_BY_WBS[code_s],
            }
        )
    return tasks


def desired_status(today: date, start_iso: str, end_iso: str) -> str:
    sd = date.fromisoformat(start_iso)
    ed = date.fromisoformat(end_iso)
    if today > ed:
        return "Done"
    if sd <= today <= ed:
        return "In Progress"
    return "To Do"


def to_jira_iso(date_iso: str, is_end: bool = False) -> str:
    # 08:00 GMT+7 = 01:00 UTC; 23:59 GMT+7 = 16:59 UTC
    return f"{date_iso}T16:59:00.000Z" if is_end else f"{date_iso}T01:00:00.000Z"


class JiraClient:
    def __init__(self, base_url: str, email: str, token: str, dry_run: bool = False):
        self.base_url = base_url.rstrip("/")
        auth = base64.b64encode(f"{email}:{token}".encode("utf-8")).decode("ascii")
        self.headers = {
            "Authorization": f"Basic {auth}",
            "Accept": "application/json",
            "Content-Type": "application/json",
        }
        self.dry_run = dry_run

    def request(self, method: str, path: str, body: dict | None = None) -> dict | None:
        if self.dry_run and method != "GET":
            print(f"  [DRY-RUN] {method} {path} -> {json.dumps(body, ensure_ascii=False)}")
            return {}
        data = json.dumps(body).encode("utf-8") if body is not None else None
        req = urllib.request.Request(self.base_url + path, data=data, headers=self.headers, method=method)
        try:
            with urllib.request.urlopen(req, timeout=20) as resp:
                raw = resp.read().decode("utf-8")
                return json.loads(raw) if raw.strip() else {}
        except urllib.error.HTTPError as e:
            err_body = e.read().decode("utf-8", errors="replace")
            raise RuntimeError(f"Jira API {method} {path} HTTP {e.code}: {err_body}") from e

    def list_project_issues(self, project_key: str) -> dict[str, dict]:
        res = self.request(
            "GET",
            f"/rest/api/3/search/jql?jql=project%3D{project_key}%20ORDER%20BY%20key%20ASC"
            f"&maxResults=100&fields=summary,issuetype,status,duedate,{START_DATE_FIELD},{SPRINT_FIELD},parent,assignee",
        )
        return {iss["key"]: iss for iss in (res or {}).get("issues", [])}

    def list_board_sprints(self, board_id: int) -> dict[int, dict]:
        res = self.request("GET", f"/rest/agile/1.0/board/{board_id}/sprint?maxResults=50")
        return {sp["id"]: sp for sp in (res or {}).get("values", [])}

    def transition(self, key: str, target_status: str, current_status: str) -> bool:
        if current_status == target_status:
            return False
        tid = TRANSITION_IDS[target_status]
        self.request("POST", f"/rest/api/3/issue/{key}/transitions", {"transition": {"id": tid}})
        return True


def main() -> int:
    parser = argparse.ArgumentParser(description="Sync WBS Excel -> Jira CIN")
    parser.add_argument("--date", help="Ngày tham chiếu YYYY-MM-DD (mặc định: hôm nay)")
    parser.add_argument("--dry-run", action="store_true", help="Chỉ in thay đổi, không gọi API ghi")
    args = parser.parse_args()

    today = date.fromisoformat(args.date) if args.date else date.today()
    env = load_env(ENV_FILE)
    client = JiraClient(env["JIRA_BASE_URL"], env["JIRA_EMAIL"], env["JIRA_API_TOKEN"], dry_run=args.dry_run)
    project_key = env.get("JIRA_PROJECT_KEY", "CIN")
    board_id = int(env.get("JIRA_BOARD_ID", "2"))

    tasks = read_wbs_tasks(WBS_EXCEL)
    if len(tasks) != 37:
        print(f"CẢNH BÁO: Đọc được {len(tasks)} task lá (kỳ vọng 37).", file=sys.stderr)

    existing = client.list_project_issues(project_key)
    sprints_live = client.list_board_sprints(board_id)

    # Index issues theo tiền tố [wbs] để đảm bảo idempotent khi chạy lại nhiều lần
    by_wbs: dict[str, str] = {}
    for key, iss in existing.items():
        summary = iss["fields"].get("summary") or ""
        m = re.match(r"^\[(\d+\.\d+)\]", summary)
        if m:
            by_wbs[m.group(1)] = key

    created_count = 0
    updated_count = 0
    transitioned_count = 0
    sprint_moved_warnings: list[str] = []

    print(f"=== Đồng bộ Jira {project_key} (board {board_id}) theo ngày {today.isoformat()} ===")

    # 1. Tạo/cập nhật 37 task lá từ WBS
    for t in tasks:
        key = by_wbs.get(t["wbs"]) or LEGACY_KEYS.get(t["wbs"])
        if key and key not in existing:
            key = None

        target_status = desired_status(today, t["start"], t["end"])
        target_sprint = SPRINTS[t["sprint"]]
        target_account = ASSIGNEES[t["owner"]]
        fields_payload = {
            "summary": t["summary"],
            START_DATE_FIELD: t["start"],
            "duedate": t["end"],
            "assignee": {"accountId": target_account},
            "parent": {"key": t["parent"]},
        }

        if key is None:
            create_payload = {
                "fields": {
                    "project": {"key": project_key},
                    "issuetype": {"name": "Task"},
                    **fields_payload,
                }
            }
            resp = client.request("POST", "/rest/api/3/issue", create_payload)
            key = (resp or {}).get("key", f"NEW-{t['wbs']}")
            created_count += 1
            current_status = "To Do"
            current_sprint_ids: set[int] = set()
            print(f"  + Tạo mới {key}: {t['summary']} ({t['start']} -> {t['end']})")
        else:
            f = existing[key]["fields"]
            current_status = f["status"]["name"]
            sp_list = f.get(SPRINT_FIELD) or []
            current_sprint_ids = {sp["id"] for sp in sp_list if isinstance(sp, dict) and "id" in sp}
            needs_update = (
                f.get("summary") != t["summary"]
                or f.get(START_DATE_FIELD) != t["start"]
                or f.get("duedate") != t["end"]
                or (f.get("assignee") or {}).get("accountId") != target_account
                or (f.get("parent") or {}).get("key") != t["parent"]
            )
            if needs_update:
                client.request("PUT", f"/rest/api/3/issue/{key}", {"fields": fields_payload})
                updated_count += 1

        # Gắn đúng Sprint (bỏ qua nếu đã nằm trong Sprint đó)
        if target_sprint["id"] not in current_sprint_ids:
            try:
                client.request("POST", f"/rest/agile/1.0/sprint/{target_sprint['id']}/issue", {"issues": [key]})
            except RuntimeError as exc:
                sprint_moved_warnings.append(f"{key} -> {target_sprint['name']} ({exc})")

        # Đồng bộ trạng thái theo ngày
        if client.transition(key, target_status, current_status):
            transitioned_count += 1

    # 2. Cập nhật các issue bổ sung (TMDB Sync, BUG-01, CR-01) để không thiếu ngày/kẹt To Do
    for ex in EXTRA_ISSUES:
        key = ex["key"]
        if key not in existing:
            continue
        f = existing[key]["fields"]
        target_account = ASSIGNEES[ex["assignee"]]
        target_sprint = SPRINTS[ex["sprint"]]
        target_status = desired_status(today, ex["start"], ex["end"])
        needs_update = (
            f.get(START_DATE_FIELD) != ex["start"]
            or f.get("duedate") != ex["end"]
            or (f.get("assignee") or {}).get("accountId") != target_account
            or (f.get("parent") or {}).get("key") != ex["parent"]
        )
        if needs_update:
            client.request(
                "PUT",
                f"/rest/api/3/issue/{key}",
                {
                    "fields": {
                        START_DATE_FIELD: ex["start"],
                        "duedate": ex["end"],
                        "assignee": {"accountId": target_account},
                        "parent": {"key": ex["parent"]},
                    }
                },
            )
            updated_count += 1
        sp_list = f.get(SPRINT_FIELD) or []
        cur_sp = {sp["id"] for sp in sp_list if isinstance(sp, dict) and "id" in sp}
        if target_sprint["id"] not in cur_sp:
            try:
                client.request("POST", f"/rest/agile/1.0/sprint/{target_sprint['id']}/issue", {"issues": [key]})
            except RuntimeError as exc:
                sprint_moved_warnings.append(f"{key} -> {target_sprint['name']} ({exc})")
        if client.transition(key, target_status, f["status"]["name"]):
            transitioned_count += 1

    # 3. Roll up Start/Due Date & Status cho Epics CIN-1..CIN-7
    epic_dates: dict[str, dict[str, list[str]]] = {}
    for t in tasks:
        ep = t["parent"]
        epic_dates.setdefault(ep, {"starts": [], "ends": []})
        epic_dates[ep]["starts"].append(t["start"])
        epic_dates[ep]["ends"].append(t["end"])
    for ep_key, rng in epic_dates.items():
        if ep_key not in existing:
            continue
        ep_start = min(rng["starts"])
        ep_end = max(rng["ends"])
        ep_status = desired_status(today, ep_start, ep_end)
        f = existing[ep_key]["fields"]
        if f.get(START_DATE_FIELD) != ep_start or f.get("duedate") != ep_end:
            client.request(
                "PUT",
                f"/rest/api/3/issue/{ep_key}",
                {"fields": {START_DATE_FIELD: ep_start, "duedate": ep_end}},
            )
            updated_count += 1
        if client.transition(ep_key, ep_status, f["status"]["name"]):
            transitioned_count += 1

    # 4. Cập nhật ngày & vòng đời trạng thái 8 Sprint theo thứ tự thời gian (chỉ 1 active sprint)
    active_sprint_name = None
    for s_name in SPRINT_ORDER:
        cfg = SPRINTS[s_name]
        sp = sprints_live.get(cfg["id"])
        if not sp:
            continue
        cur_state = sp["state"]
        sd = date.fromisoformat(cfg["start"])
        ed = date.fromisoformat(cfg["end"])
        start_iso = to_jira_iso(cfg["start"], is_end=False)
        end_iso = to_jira_iso(cfg["end"], is_end=True)

        if cur_state == "closed":
            continue

        if today > ed:
            if cur_state == "future":
                client.request(
                    "PUT",
                    f"/rest/agile/1.0/sprint/{cfg['id']}",
                    {"name": cfg["name"], "startDate": start_iso, "endDate": end_iso, "state": "active"},
                )
            client.request(
                "PUT",
                f"/rest/agile/1.0/sprint/{cfg['id']}",
                {"name": cfg["name"], "startDate": start_iso, "endDate": end_iso, "state": "closed"},
            )
            print(f"  ✓ Đóng Sprint quá hạn: {cfg['name']} ({cfg['start']} -> {cfg['end']})")
        elif sd <= today <= ed:
            client.request(
                "PUT",
                f"/rest/agile/1.0/sprint/{cfg['id']}",
                {"name": cfg["name"], "startDate": start_iso, "endDate": end_iso, "state": "active"},
            )
            active_sprint_name = f"{cfg['name']} ({cfg['start']} -> {cfg['end']})"
            print(f"  ▶ Sprint hiện hành (active): {active_sprint_name}")
        else:
            # Future sprint: cập nhật ngày kế hoạch để Timeline khớp tài liệu
            cur_s = (sp.get("startDate") or "")[:10]
            cur_e = (sp.get("endDate") or "")[:10]
            if cur_s != cfg["start"] or cur_e != cfg["end"]:
                client.request(
                    "PUT",
                    f"/rest/agile/1.0/sprint/{cfg['id']}",
                    {"name": cfg["name"], "startDate": start_iso, "endDate": end_iso, "state": "future"},
                )

    print(
        f"Hoàn tất: tạo mới={created_count}, cập nhật trường={updated_count}, "
        f"chuyển trạng thái={transitioned_count}, active_sprint={active_sprint_name or 'không có'}"
    )
    if sprint_moved_warnings:
        print("Lưu ý gán Sprint (không gây lỗi dừng):")
        for w in sprint_moved_warnings:
            print("  -", w)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
