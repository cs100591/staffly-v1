#!/usr/bin/env python3
"""
Agent Harness - Main entry point for long-running agent system
Manages session initialization and progress tracking
"""

import json
import os
import sys
import subprocess
from datetime import datetime
from pathlib import Path


class AgentHarness:
    def __init__(self, project_dir: str = "."):
        self.project_dir = Path(project_dir)
        self.feature_file = self.project_dir / "feature_list.json"
        self.progress_file = self.project_dir / "claude-progress.txt"
        self.init_script = self.project_dir / "init.sh"

    def check_environment(self) -> bool:
        """Check if project is properly initialized"""
        required_files = [self.feature_file, self.progress_file]
        missing = [f for f in required_files if not f.exists()]

        if missing:
            print(f"❌ Missing required files: {[f.name for f in missing]}")
            print("Run initializer agent first to set up the project.")
            return False
        return True

    def get_next_feature(self) -> dict:
        """Get the next incomplete feature"""
        with open(self.feature_file, "r") as f:
            data = json.load(f)

        incomplete = [f for f in data["features"] if not f["passes"]]

        if not incomplete:
            return None

        # Sort by priority
        priority_order = {"high": 0, "medium": 1, "low": 2}
        incomplete.sort(key=lambda x: priority_order.get(x["priority"], 3))

        return incomplete[0]

    def update_feature_status(self, feature_id: str, passes: bool, notes: str = ""):
        """Update the status of a feature"""
        with open(self.feature_file, "r") as f:
            data = json.load(f)

        for feature in data["features"]:
            if feature["id"] == feature_id:
                feature["passes"] = passes
                if notes:
                    feature["notes"] = notes
                break

        # Update metadata
        data["metadata"]["last_updated"] = datetime.now().isoformat()
        data["metadata"]["completed_features"] = sum(
            1 for f in data["features"] if f["passes"]
        )

        with open(self.feature_file, "w") as f:
            json.dump(data, f, indent=2)

        print(f"✅ Updated feature {feature_id}: passes={passes}")

    def append_progress(self, entry: str):
        """Append a new entry to the progress log"""
        # Read existing content
        content = ""
        if self.progress_file.exists():
            with open(self.progress_file, "r") as f:
                content = f.read()

        # Insert new entry after the header
        lines = content.split("\n")
        separator_idx = None
        for i, line in enumerate(lines):
            if line.strip() == "---":
                separator_idx = i
                break

        if separator_idx is not None:
            new_content = (
                "\n".join(lines[: separator_idx + 1])
                + "\n\n"
                + entry
                + "\n".join(lines[separator_idx + 1 :])
            )
        else:
            new_content = entry + "\n\n" + content

        with open(self.progress_file, "w") as f:
            f.write(new_content)

        print(f"✅ Progress logged")

    def get_progress_stats(self) -> dict:
        """Get project progress statistics"""
        if not self.feature_file.exists():
            return {"error": "Feature file not found"}

        with open(self.feature_file, "r") as f:
            data = json.load(f)

        total = len(data["features"])
        completed = sum(1 for f in data["features"] if f["passes"])
        incomplete = total - completed

        categories = {}
        for f in data["features"]:
            cat = f["category"]
            if cat not in categories:
                categories[cat] = {"total": 0, "completed": 0}
            categories[cat]["total"] += 1
            if f["passes"]:
                categories[cat]["completed"] += 1

        return {
            "total_features": total,
            "completed": completed,
            "incomplete": incomplete,
            "progress_percentage": round((completed / total * 100), 2)
            if total > 0
            else 0,
            "categories": categories,
        }

    def initialize_project(self, project_name: str, description: str):
        """Initialize a new project with templates"""
        print(f"🚀 Initializing project: {project_name}")

        # Copy templates
        template_dir = Path(__file__).parent

        # Create feature list from template
        with open(template_dir / "feature_list.template.json", "r") as f:
            feature_data = json.load(f)

        feature_data["project_name"] = project_name
        feature_data["description"] = description
        feature_data["metadata"]["created_at"] = datetime.now().isoformat()
        feature_data["metadata"]["last_updated"] = datetime.now().isoformat()

        with open(self.feature_file, "w") as f:
            json.dump(feature_data, f, indent=2)

        # Create progress file from template
        with open(template_dir / "claude-progress.template.txt", "r") as f:
            progress_template = f.read()

        with open(self.progress_file, "w") as f:
            f.write(progress_template)

        # Copy init.sh
        with open(template_dir / "init.sh", "r") as f:
            init_content = f.read()

        with open(self.init_script, "w") as f:
            f.write(init_content)

        # Make init.sh executable
        self.init_script.chmod(0o755)

        # Initialize git
        if not (self.project_dir / ".git").exists():
            subprocess.run(["git", "init"], cwd=self.project_dir, capture_output=True)
            subprocess.run(
                ["git", "add", "."], cwd=self.project_dir, capture_output=True
            )
            subprocess.run(
                [
                    "git",
                    "commit",
                    "-m",
                    "Initial commit: Project setup with agent harness",
                ],
                cwd=self.project_dir,
                capture_output=True,
            )

        print(f"✅ Project initialized successfully!")
        print(f"   📋 Feature list: {self.feature_file}")
        print(f"   📝 Progress log: {self.progress_file}")
        print(f"   🚀 Init script: {self.init_script}")
        print(f"")
        print(f"Next steps:")
        print(f"1. Customize feature_list.json with your specific features")
        print(f"2. Start implementing features one by one")


def main():
    if len(sys.argv) < 2:
        print("Usage: python harness.py <command> [args]")
        print("Commands:")
        print("  init <project_name> [description]  - Initialize new project")
        print("  next                               - Show next feature to implement")
        print("  stats                              - Show project statistics")
        print("  update <feature_id> <passes> [notes] - Update feature status")
        sys.exit(1)

    command = sys.argv[1]
    harness = AgentHarness()

    if command == "init":
        if len(sys.argv) < 3:
            print("Usage: python harness.py init <project_name> [description]")
            sys.exit(1)
        project_name = sys.argv[2]
        description = sys.argv[3] if len(sys.argv) > 3 else ""
        harness.initialize_project(project_name, description)

    elif command == "next":
        if not harness.check_environment():
            sys.exit(1)
        feature = harness.get_next_feature()
        if feature:
            print(f"\n🎯 Next Feature: {feature['id']}")
            print(f"   Category: {feature['category']}")
            print(f"   Priority: {feature['priority']}")
            print(f"   Description: {feature['description']}")
            print(f"\n   Steps:")
            for i, step in enumerate(feature["steps"], 1):
                print(f"   {i}. {step}")
        else:
            print("✅ All features complete!")

    elif command == "stats":
        if not harness.check_environment():
            sys.exit(1)
        stats = harness.get_progress_stats()
        print(f"\n📊 Project Statistics")
        print(f"   Total Features: {stats['total_features']}")
        print(f"   Completed: {stats['completed']}")
        print(f"   Incomplete: {stats['incomplete']}")
        print(f"   Progress: {stats['progress_percentage']}%")
        print(f"\n   By Category:")
        for cat, data in stats["categories"].items():
            print(f"   - {cat}: {data['completed']}/{data['total']}")

    elif command == "update":
        if len(sys.argv) < 4:
            print("Usage: python harness.py update <feature_id> <true/false> [notes]")
            sys.exit(1)
        feature_id = sys.argv[2]
        passes = sys.argv[3].lower() == "true"
        notes = sys.argv[4] if len(sys.argv) > 4 else ""
        harness.update_feature_status(feature_id, passes, notes)

    else:
        print(f"Unknown command: {command}")
        sys.exit(1)


if __name__ == "__main__":
    main()
