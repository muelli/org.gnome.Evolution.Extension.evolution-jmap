# SPDX-FileCopyrightText: 2026 Tobias Mueller <muelli@cryptobitch.de>
# SPDX-License-Identifier: AGPL-3.0-or-later
"""Run: python3 .github/scripts/test_newest_release.py"""

import importlib.util
import pathlib
import unittest

path = pathlib.Path(__file__).with_name("newest-release.py")
spec = importlib.util.spec_from_file_location("newest_release", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


def newer(current, *tags, drafts=()):
    releases = [{"tag_name": t, "draft": t in drafts} for t in tags]
    return module.newer(current, releases)


class NewestRelease(unittest.TestCase):
    def test_a_release_is_newer_than_its_candidates(self):
        self.assertEqual(newer("v0.8.2-rc5", "v0.8.2-rc5", "v0.8.2", "v0.8.1"), "v0.8.2")
        self.assertIsNone(newer("v0.8.2", "v0.8.2-rc5", "v0.8.2"))

    def test_numbers_do_not_sort_as_text(self):
        self.assertEqual(newer("v0.8.2-rc9", "v0.8.2-rc9", "v0.8.2-rc10"), "v0.8.2-rc10")
        self.assertEqual(newer("v0.8.9", "v0.8.9", "v0.8.10"), "v0.8.10")

    def test_the_next_candidate_is_newer_than_the_last_release(self):
        self.assertEqual(newer("v0.8.2", "v0.8.3-rc1", "v0.8.2"), "v0.8.3-rc1")

    def test_other_tags_and_drafts_do_not_count(self):
        self.assertIsNone(newer("v0.8.2", "jmap-proto-v0.9.1", "nightly", "v9"))
        self.assertIsNone(newer("v0.8.2", "v0.8.3", drafts=("v0.8.3",)))

    def test_no_release_and_no_step_back(self):
        self.assertIsNone(newer("v0.8.2"))
        self.assertIsNone(newer("v0.8.2", "v0.8.1"))

    def test_the_newest_final_release_is_no_candidate_and_no_draft(self):
        def final(*tags, drafts=()):
            releases = [{"tag_name": t, "draft": t in drafts} for t in tags]
            return module.newest_final(releases)

        self.assertEqual(final("v0.8.3-rc1", "v0.8.2", "v0.8.2-rc5", "v0.8.1"), "v0.8.2")
        self.assertEqual(final("v0.8.10", "v0.8.9", "jmap-proto-v0.9.1"), "v0.8.10")
        self.assertEqual(final("v0.8.3", "v0.8.2", drafts=("v0.8.3",)), "v0.8.2")
        self.assertIsNone(final("v0.8.2-rc5"))


if __name__ == "__main__":
    unittest.main()
