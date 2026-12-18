# shellcheck shell=bash
# =============================================================================
# lib/core/config.sh — defaults & resolved configuration
# Overridable via flags (see lib/core/cli.sh) or environment variables.
# Sourced by install.sh; sets module-global variables at source time.
# =============================================================================
APP_NAME="eRegister Lesotho"
CURRENT_VERSION_DEFAULT="0.92"        # assumed version of an existing install
TARGET_VERSION="v1"

INSTALL_BASE="${EREGISTER_INSTALL_BASE:-/var/lib}"   # default install dir
# Global ref override: a comma-separated preference list tried against EVERY
# repo, in order, falling back to that repo's default ref below if none exist.
# Because the repos don't share a branch name, "Bokang-changes,main" resolves to
# Bokang-changes on the stack repos and main on the asset repos.
# Empty = use the per-repo defaults below.
TARGET_REF="${EREGISTER_TARGET_REF:-}"
ASSUME_YES="${EREGISTER_ASSUME_YES:-0}"
FORCE="0"
USE_COLOR="auto"

# Existing (0.92) deployment layout
OLD_DOCKER_DIR="${EREGISTER_OLD_DOCKER_DIR:-${HOME}/bahmni_docker}"
EMR_CONTAINER="${EREGISTER_EMR_CONTAINER:-bahmni_docker-emr-service-1}"
# Fallback container name tried when EMR_CONTAINER isn't running. Some
# deployments name the service with underscores instead of the compose default
# (hyphen). If neither is up, the installer asks the user for the name.
EMR_CONTAINER_ALT="${EREGISTER_EMR_CONTAINER_ALT:-bahmni_docker_emr_service_1}"

# OpenMRS DB credentials (used inside the running EMR container for the dump).
# The password is NOT hard-coded: it is prompted interactively at runtime, or
# taken from EREGISTER_DB_PASS for non-interactive/CI use.
DB_NAME="${EREGISTER_DB_NAME:-openmrs}"
DB_USER="${EREGISTER_DB_USER:-root}"
DB_PASS="${EREGISTER_DB_PASS:-}"

# v1 (target) stack — compose service names + the OCL config dir *inside* the
# EMR service. Used by the post-startup OCL concept-name fix (ocl-fix.sh).
# The v1 DB password is normally the container's own MYSQL_ROOT_PASSWORD; set
# EREGISTER_DB_PASS only if it differs.
DB_SERVICE="${EREGISTER_DB_SERVICE:-openmrsdb}"
EMR_SERVICE="${EREGISTER_EMR_SERVICE:-openmrs}"
OCL_DIR="${EREGISTER_OCL_DIR:-/openmrs/data/configuration/ocl}"
# Reports runs as its own compose service (often behind a 'reports' profile);
# started explicitly after the main stack comes up.
REPORTS_SERVICE="${EREGISTER_REPORTS_SERVICE:-reports}"

# --- Concept dictionary import ----------------------------------------------
# After the v1 stack is up, the concept dictionary shipped in the
# eregister_concepts_release_v1 clone is loaded into the 'openmrs' database of
# the openmrsdb service. See lib/upgrade/concepts.sh.
IMPORT_CONCEPTS="${EREGISTER_IMPORT_CONCEPTS:-1}"     # 0 (or --no-concepts) disables it
# Which dump inside the concepts repo to import. The repo's own tooling names
# each release with a timestamp — run_concept_dump.sh writes
# omrs_concept_dictionary_$(date +%Y%m%d_%H%M%S).sql — so there is no fixed
# filename to pin: today's is omrs_concept_dictionary_20260804.sql, and the next
# release lands beside it under a new name. Leave CONCEPTS_SQL_NAME EMPTY to
# pick the newest file matching CONCEPTS_SQL_PATTERN (the normal case); set it
# to pin one exact filename.
CONCEPTS_SQL_NAME="${EREGISTER_CONCEPTS_SQL_NAME:-}"
CONCEPTS_SQL_PATTERN="${EREGISTER_CONCEPTS_SQL_PATTERN:-omrs_concept_dictionary*.sql}"
# --- OpenMRS report definition import ---------------------------------------
# The openmrs_reporting_release clone ships a mysqldump of the OpenMRS
# reporting module's serialized_object table — the report/cohort/indicator
# definitions the Reports app lists. It is loaded into the same 'openmrs'
# database of the openmrsdb service. See lib/upgrade/reporting.sh.
# Cloned by install.sh; imported by catch-up.sh (install.sh only clones it —
# the stack has just booted there and the DB is not usable yet).
IMPORT_REPORTING="${EREGISTER_IMPORT_REPORTING:-1}"   # 0 (or --no-reporting) disables it
# Which .sql file(s) in that clone to feed in. The repo currently holds exactly
# one, Serialized_Object.sql, but nothing about the import depends on that:
# leave REPORTING_SQL_NAME EMPTY to import every file matching
# REPORTING_SQL_PATTERN at the top of the clone, in filename order, so a second
# dump added upstream is picked up without a code change. Set it to pin one
# exact filename.
REPORTING_SQL_NAME="${EREGISTER_REPORTING_SQL_NAME:-}"
REPORTING_SQL_PATTERN="${EREGISTER_REPORTING_SQL_PATTERN:-*.sql}"

# Raw base for self-bootstrapping the standalone helpers (kept in sync with the
# same default in install.sh / ocl-fix.sh / import-concepts.sh).
RAW_BASE="${EREGISTER_RAW_BASE:-https://raw.githubusercontent.com/Lesotho-eRegister-v1/upgrade-to-v1/refs/heads/main}"

# --- Clinical observation form import ---------------------------------------
# The clinical-obs-forms clone holds Bahmni Form Builder JSON exports. They are
# deployed over the REST API by bin/bahmni_form_import.sh — the scripted
# equivalent of the Implementer Interface's "Import" button — once at the end of
# the upgrade and DAILY thereafter. See lib/upgrade/forms.sh.
IMPORT_FORMS="${EREGISTER_IMPORT_FORMS:-1}"           # 0 (or --no-forms) disables it
# EMR endpoint and account the importer authenticates with. The password is NOT
# hard-coded: it is prompted at runtime, or taken from EREGISTER_BAHMNI_PASS for
# non-interactive/CI use, and stored 0600 in FORM_IMPORT_ENV for the daily job.
BAHMNI_URL="${EREGISTER_BAHMNI_URL:-https://localhost}"
BAHMNI_USER="${EREGISTER_BAHMNI_USER:-superman}"
BAHMNI_PASS="${EREGISTER_BAHMNI_PASS:-${BAHMNI_PASS:-}}"
# The stack ships a self-signed certificate, so curl needs -k by default.
FORM_IMPORT_INSECURE="${EREGISTER_FORM_IMPORT_INSECURE:-1}"
# Where the importer, the scheduled wrapper, its credentials, its log and its
# scratch dir live, plus the unit/file basename shared by the systemd units and
# the cron.d file.
FORM_IMPORT_SCRIPT="${EREGISTER_FORM_IMPORT_SCRIPT:-/usr/local/bin/bahmni-form-import.sh}"
FORM_IMPORT_RUNNER="${EREGISTER_FORM_IMPORT_RUNNER:-/usr/local/bin/eregister-form-import.sh}"
FORM_IMPORT_ENV="${EREGISTER_FORM_IMPORT_ENV:-/etc/eregister/form-import.env}"
FORM_IMPORT_LOG="${EREGISTER_FORM_IMPORT_LOG:-/var/log/eregister-form-import.log}"
FORM_IMPORT_UNIT="${EREGISTER_FORM_IMPORT_UNIT:-eregister-form-import}"
# Daily, deliberately AFTER the auto-pull run (02:30) so each night's import
# sees the forms that were pulled the same night.
FORM_IMPORT_ONCALENDAR="${EREGISTER_FORM_IMPORT_ONCALENDAR:-*-*-* 03:30:00}"
FORM_IMPORT_CRON="${EREGISTER_FORM_IMPORT_CRON:-30 3 * * *}"
# The scheduled runner refreshes the clinical-obs-forms clone itself before
# importing, so the daily import still picks up new forms on a host where
# auto-pull was declined. Set to 0 to import strictly what is on disk.
FORM_IMPORT_SELF_PULL="${EREGISTER_FORM_IMPORT_SELF_PULL:-1}"

# --- Entity decode of the deployed form JSON ---------------------------------
# The EMR keeps the forms it has imported as JSON inside the openmrs container,
# and some of those files come back out with their markup HTML-escaped: &amp;
# &lt; &gt; where the author wrote & < >. The clinical app then renders the
# entity text itself. catch-up.sh decodes them in place after the form import
# and before the EMR is reloaded. See _forms_decode_entities in
# lib/upgrade/forms.sh. 0 (or --no-decode) skips it.
FORM_DECODE="${EREGISTER_FORM_DECODE:-1}"
# The folder to decode, as seen INSIDE the EMR service (not a host path).
FORM_DECODE_DIR="${EREGISTER_FORM_DECODE_DIR:-/home/bahmni/clinical_forms}"
# Upper bound on the decode passes, because the escaping nests: &amp;lt; is
# "&lt;" escaped a second time, and one pass over it only gets back to &lt;. The
# loop stops as soon as a pass finds nothing left to change, so this caps only
# how deep a nesting can be unwound in one run.
FORM_DECODE_MAX_PASSES="${EREGISTER_FORM_DECODE_MAX_PASSES:-5}"
# Run ONLY that decode and stop (--decode). The fast path for a site whose forms
# are already deployed and just need the entity clean-up: no repo is updated,
# nothing is imported or scheduled, no health probe runs and the EMR is left
# alone. See catch_up in lib/upgrade/catchup.sh.
CATCHUP_DECODE_ONLY="${EREGISTER_CATCHUP_DECODE_ONLY:-0}"
# Force-redeploy every form in the clone and stop (--reimport). For a site whose
# EMR lost the <form-uuid>.json files it keeps in /home/bahmni/clinical_forms —
# e.g. after that folder (the clinical-obs-forms clone) was deleted and cloned
# again. The importer would call every form "unchanged" and skip it; this passes
# it --force, so each form goes out as a NEW version with a fresh JSON file.
# The entity decode then runs over what the EMR wrote (--no-decode skips it).
CATCHUP_REIMPORT_ONLY="${EREGISTER_CATCHUP_REIMPORT_ONLY:-0}"

# --- Publishing the deployed forms -------------------------------------------
# The Implementer Interface's "Import" button leaves a form in DRAFT: it is
# deployed but not offered in the clinical app until someone clicks "Publish".
# The importer therefore publishes each form it deploys, over the same endpoint
# that button uses (POST /openmrs/ws/rest/v1/bahmniie/form/publish).
#
# It RE-ASSERTS: a form skipped as unchanged is still checked and published if
# it is not, which is what fixes a site whose forms were deployed before this
# was done. The flip side is that a form deliberately unpublished by hand comes
# back published on the next run — set this to 0 (or pass --no-publish) there.
#
# Passed to the importer, and to the daily job, as BAHMNI_PUBLISH in
# FORM_IMPORT_ENV. See lib/upgrade/forms.sh.
FORM_PUBLISH="${EREGISTER_FORM_PUBLISH:-1}"

# --- Retiring the forms a deployment replaces --------------------------------
# Straight before the import, catch-up.sh marks every LIVE form whose name
# matches FORM_RETIRE_NAME_LIKE retired in the 'openmrs' database:
#
#   UPDATE form SET retired = 1, retired_by = <by>, date_retired = NOW(),
#          retire_reason = '<reason>'
#   WHERE name LIKE '<pattern>' AND retired = 0;
#
# WHY: a release deploys the year's forms as a set, and the previous set has to
# stop being offered at the same moment the new one arrives. OpenMRS retires
# rather than deletes, so the rows and every observation recorded against them
# stay exactly as they are — this is reversible with one statement.
#
# `AND retired = 0` is this script's own addition to the statement, for the same
# reason idgen.sh carries it: without it every run rewrites date_retired on rows
# that were retired months ago, and the report claims a change it did not make.
#
# It runs INSIDE the form-import step, after the operator has agreed to import —
# retiring the old set and then not deploying the new one would leave the site
# with no forms at all. See _forms_retire_stale in lib/upgrade/forms.sh.
# 0 (or --no-retire-forms) skips it; --no-forms skips it with the whole step.
FORM_RETIRE="${EREGISTER_FORM_RETIRE:-1}"
# The SQL LIKE pattern matched against form.name. % is "any run of characters",
# so the default catches every form with 2026 anywhere in its name.
FORM_RETIRE_NAME_LIKE="${EREGISTER_FORM_RETIRE_NAME_LIKE:-%2026%}"
FORM_RETIRE_REASON="${EREGISTER_FORM_RETIRE_REASON:-deploying latest forms with the latest changes - kgatman}"
# users.user_id recorded as the retiring user. 1 is the default admin account.
FORM_RETIRE_BY="${EREGISTER_FORM_RETIRE_BY:-1}"

# --- Retiring a disused identifier source ------------------------------------
# One row of idgen_identifier_source in the 'openmrs' database is marked retired
# by catch-up.sh: the source stops being offered for new identifiers, while the
# row and every identifier it has already issued stay exactly as they are. The
# statement carries `AND retired = 0`, so the second and every later run match
# nothing — the database is its own state file. See lib/upgrade/idgen.sh.
IDGEN_RETIRE="${EREGISTER_IDGEN_RETIRE:-1}"          # 0 (or --no-idgen) disables it
# The id to retire. Auto-increment ids are per-site, so a site whose table is
# numbered differently sets this (or passes --no-idgen); the step reads the row
# first and reports the NAME it is about to retire, and does nothing at all when
# there is no such id.
IDGEN_RETIRE_ID="${EREGISTER_IDGEN_RETIRE_ID:-14}"
IDGEN_RETIRE_REASON="${EREGISTER_IDGEN_RETIRE_REASON:-No longer in use}"
# users.user_id recorded as the retiring user. 1 is the default admin account.
IDGEN_RETIRE_BY="${EREGISTER_IDGEN_RETIRE_BY:-1}"

# --- Report group roles (opt-in) ---------------------------------------------
# The customised ReportsController shows a report group only to a user holding
# "Reports-<Sub-Group>". --fix-report-roles creates those 14 roles, makes each
# inherit Reports-App and gives them all to REPORT_ROLES_USER. Off by default.
# See lib/upgrade/reportroles.sh.
REPORT_ROLES_FIX="${EREGISTER_REPORT_ROLES_FIX:-0}"   # 1 (or --fix-report-roles) enables it
REPORT_ROLES_USER="${EREGISTER_REPORT_ROLES_USER:-superman}"

# --- HIE client credentials (opt-in) -----------------------------------------
# --hie-configs writes registrationcore.mpi.username/password, derived from the
# facility code, into the EMR's openmrs-runtime.properties. Off by default; the
# code is prompted for unless HIE_FACILITY_CODE is set. See lib/upgrade/hieconfigs.sh.
HIE_CONFIGS="${EREGISTER_HIE_CONFIGS:-0}"              # 1 (or --hie-configs) enables it
HIE_FACILITY_CODE="${EREGISTER_HIE_FACILITY_CODE:-}"
HIE_PROPERTIES="${EREGISTER_HIE_PROPERTIES:-/openmrs/data/openmrs-runtime.properties}"

# --- Scheduled concept-dictionary import ------------------------------------
# A job of its own, separate from the daily form import: it keeps the
# eregister_concepts_release_v1 clone current and imports the dump it holds into
# the 'openmrs' database of the openmrsdb container — but only when the dump has
# actually changed since the last import (sha256, recorded in
# CONCEPT_IMPORT_STATE). See lib/upgrade/concepts.sh.
CONCEPT_IMPORT="${EREGISTER_CONCEPT_IMPORT:-1}"       # 0 disables the job
CONCEPT_IMPORT_RUNNER="${EREGISTER_CONCEPT_IMPORT_RUNNER:-/usr/local/bin/eregister-concept-import.sh}"
CONCEPT_IMPORT_LOG="${EREGISTER_CONCEPT_IMPORT_LOG:-/var/log/eregister-concept-import.log}"
CONCEPT_IMPORT_UNIT="${EREGISTER_CONCEPT_IMPORT_UNIT:-eregister-concept-import}"
# Daily, after the auto-pull (02:30) and the form import (03:30) — the three
# jobs are independent, but this order means each sees the night's fresh repos.
CONCEPT_IMPORT_ONCALENDAR="${EREGISTER_CONCEPT_IMPORT_ONCALENDAR:-*-*-* 04:30:00}"
CONCEPT_IMPORT_CRON="${EREGISTER_CONCEPT_IMPORT_CRON:-30 4 * * *}"
# The runner refreshes the concepts clone itself before looking at it, so the job
# still works on a host where auto-pull was declined. 0 = import what is on disk.
CONCEPT_IMPORT_SELF_PULL="${EREGISTER_CONCEPT_IMPORT_SELF_PULL:-1}"
# The FIRST import is deferred rather than done inline at the end of the upgrade.
# A stack that has just been started is not ready for it: openmrsdb answers long
# before the EMR is up, but the dictionary only makes sense once the instance has
# finished booting and the OCL import has run — hours, not minutes, on the
# hardware these sites use. So the installer schedules one delayed run and lets
# the daily job take over from there. 0 = no delayed run (the daily job is then
# the first one). The delay is in SECONDS so every backend can use it verbatim.
CONCEPT_IMPORT_FIRST_RUN="${EREGISTER_CONCEPT_IMPORT_FIRST_RUN:-1}"
CONCEPT_IMPORT_FIRST_DELAY_SEC="${EREGISTER_CONCEPT_IMPORT_FIRST_DELAY_SEC:-10800}"   # 3h
# OpenMRS caches concepts, so a fresh dictionary is invisible until the EMR is
# restarted. Off by default: that is 30+ minutes of downtime, which is not a
# thing to do unattended without saying so. When 0, the log and the catch-up
# report say a restart is pending.
CONCEPT_IMPORT_RESTART_EMR="${EREGISTER_CONCEPT_IMPORT_RESTART_EMR:-0}"

# --- Daily backup of the live v1 database ------------------------------------
# Distinct from the one-off pre-upgrade dump in BACKUP_SQL: this is the rolling
# nightly backup of the running site, taken out of the openmrsdb service. See
# lib/upgrade/dbbackup.sh.
DB_BACKUP="${EREGISTER_DB_BACKUP:-1}"                 # 0 (or --no-db-backup) disables it
DB_BACKUP_RUNNER="${EREGISTER_DB_BACKUP_RUNNER:-/usr/local/bin/eregister-db-backup.sh}"
DB_BACKUP_LOG="${EREGISTER_DB_BACKUP_LOG:-/var/log/eregister-db-backup.log}"
DB_BACKUP_UNIT="${EREGISTER_DB_BACKUP_UNIT:-eregister-db-backup}"
# 01:30 — deliberately BEFORE the auto-pull (02:30), the form import (03:30) and
# the concept import (04:30), so each night's dump shows the database as it was
# before any of those ran. That is the state you want to go back to when one of
# them turns out to have been a bad idea.
DB_BACKUP_ONCALENDAR="${EREGISTER_DB_BACKUP_ONCALENDAR:-*-*-* 01:30:00}"
DB_BACKUP_CRON="${EREGISTER_DB_BACKUP_CRON:-30 1 * * *}"
# How many dumps to keep. Two weeks of daily dumps is enough to notice and undo
# a bad night, and small enough that a site's disk survives it — the compressed
# openmrs database is typically a few hundred MB.
DB_BACKUP_KEEP="${EREGISTER_DB_BACKUP_KEEP:-14}"
# gzip the dump. Off (0) only if something downstream wants plain .sql.
DB_BACKUP_COMPRESS="${EREGISTER_DB_BACKUP_COMPRESS:-1}"
# Take one dump immediately when the job is installed, rather than waiting for
# the first nightly firing. Advisory: straight after an upgrade the database may
# not be accepting connections yet, and that is reported, not treated as a
# failure. 0 = let the timer take the first one.
DB_BACKUP_FIRST_RUN="${EREGISTER_DB_BACKUP_FIRST_RUN:-1}"

# --- Catch-up / reconcile (catch-up.sh) -------------------------------------
# catch-up.sh re-checks everything install.sh is meant to have set up and redoes
# only what is missing or out of date. Its checks are read-only; the one thing it
# acts on is the EMR service, recreated as the last job (see CATCHUP_RECREATE_EMR
# below). See lib/upgrade/catchup.sh.
# Update bahmni-docker-ls (the stack itself) along with the asset repos. The
# files change on disk only — nothing is restarted — so the new compose/config
# takes effect at the site's next maintenance window.
CATCHUP_STACK_REPO="${EREGISTER_CATCHUP_STACK_REPO:-1}"
# Query the openmrs DB for a concept count in the health report (read-only).
CATCHUP_DB_CHECK="${EREGISTER_CATCHUP_DB_CHECK:-1}"
# Seconds each HTTP health probe may take before it is called unreachable.
CATCHUP_HTTP_TIMEOUT="${EREGISTER_CATCHUP_HTTP_TIMEOUT:-15}"
# Second-to-last job of a catch-up run: apply the compose files to the WHOLE
# stack —
#   docker compose up -d        (in RESTORE_DIR)
# catchup_repos has just fast-forwarded bahmni-docker-ls, which IS those compose
# files; without this nothing applies them, and a site could sit indefinitely on
# files it had already pulled. `up -d` is a reconcile, not a restart: a service
# whose resolved definition did not change is left running untouched, so on a
# site whose stack repo did not move this is a no-op. Named volumes (the patient
# data) are never touched. 0 (or --no-compose-up) skips it.
CATCHUP_COMPOSE_UP="${EREGISTER_CATCHUP_COMPOSE_UP:-1}"
# Add `--pull always` to that command, so a release that moves an image tag in
# place is picked up too. Off by default: it turns a fast local reconcile into a
# download over whatever link the site has. 1 (or --pull-images) enables it.
CATCHUP_COMPOSE_PULL="${EREGISTER_CATCHUP_COMPOSE_PULL:-0}"
# Final job of a catch-up run: recreate the EMR service so it picks up the
# config, omods and forms that were just refreshed —
#   docker compose up -d --force-recreate --renew-anon-volumes <EMR_SERVICE>
# This is the ONE part of catch-up that touches a running container: the EMR
# goes down and needs its usual 30+ minutes to come back, and the service's
# ANONYMOUS volumes are discarded and re-seeded (named volumes, and the separate
# openmrsdb service, are untouched). 0 (or --no-recreate) skips it.
CATCHUP_RECREATE_EMR="${EREGISTER_CATCHUP_RECREATE:-1}"
# Bring dependency repos onto their pinned ref even when they carry uncommitted
# local changes or sit on another branch — i.e. `git checkout -f` + `reset
# --hard`, DISCARDING that work. Off by default: sites do hand-edit config, and
# silently throwing that away is the one destructive thing catch-up could do.
CATCHUP_FORCE_REPOS="${EREGISTER_CATCHUP_FORCE_REPOS:-0}"

# --- Auto-update (periodic git pull of the v1 asset/config repos) ------------
# After a successful upgrade, a scheduled job keeps the asset/config repos
# (standard-config-ls, implementer-interface-release, openmrs-v1-modules,
# clinical-obs-forms, dhisconnector_mappings_v1, eregister_concepts_release_v1,
# openmrs_reporting_release)
# in sync with their remotes.
# Implemented as a systemd timer
# where systemd is available, else an /etc/cron.d entry. See lib/upgrade/autopull.sh.
AUTO_PULL="${EREGISTER_AUTO_PULL:-1}"                 # 0 disables the whole feature
# Schedule. systemd uses OnCalendar; cron uses a 5-field crontab expression.
# Defaults are kept roughly equivalent (daily at 02:30, local time).
AUTO_PULL_ONCALENDAR="${EREGISTER_AUTO_PULL_ONCALENDAR:-*-*-* 02:30:00}"
AUTO_PULL_CRON="${EREGISTER_AUTO_PULL_CRON:-30 2 * * *}"
# Where the standalone updater is installed, where it logs, and the unit/file
# basename shared by the systemd units and the cron.d file.
AUTO_PULL_SCRIPT="${EREGISTER_AUTO_PULL_SCRIPT:-/usr/local/bin/eregister-autopull.sh}"
AUTO_PULL_LOG="${EREGISTER_AUTO_PULL_LOG:-/var/log/eregister-autopull.log}"
AUTO_PULL_UNIT="${EREGISTER_AUTO_PULL_UNIT:-eregister-autopull}"

# Source repositories
# This repo (the installer itself). catch-up.sh keeps a checkout at
# UPGRADE_REPO_DIR and updates it before doing anything else, so a site always
# reconciles against the latest version of these scripts.
REPO_UPGRADE="${EREGISTER_UPGRADE_REPO:-https://github.com/Lesotho-eRegister-v1/upgrade-to-v1}"
REF_UPGRADE="${EREGISTER_UPGRADE_REF:-main}"
REPO_BAHMNI_DOCKER="https://github.com/Lesotho-eRegister-v1/bahmni-docker-ls"
REPO_STANDARD_CONFIG="https://github.com/Lesotho-eRegister-v1/standard-config-ls"
REPO_CONFIG_092="https://github.com/eRegister/bahmni_config092"
# v1 assets cloned alongside the stack under <base>/v1: OpenMRS omods, the
# implementer-interface build, and the clinical observation form definitions.
REPO_OPENMRS_MODULES="https://github.com/Lesotho-eRegister-v1/openmrs-v1-modules"
REPO_IMPL_INTERFACE="https://github.com/Lesotho-eRegister-v1/implementer-interface-release"
REPO_OBS_FORMS="https://github.com/Lesotho-eRegister-v1/clinical-obs-forms"
# DHIS2 connector mappings — content that keeps changing after deployment, so
# it is cloned with the other assets and kept in sync by the auto-pull job.
REPO_DHIS_MAPPINGS="https://github.com/Lesotho-eRegister-v1/dhisconnector_mappings_v1"
# Concept dictionary release — also evolves after deployment, so it is cloned
# with the other assets and kept in sync by the auto-pull job.
REPO_CONCEPTS="https://github.com/Lesotho-eRegister-v1/eregister_concepts_release_v1"
# OpenMRS report definitions (serialized_object dump) — a release repo like the
# concepts one: new reports arrive in it after deployment, so it is cloned with
# the other assets and kept in sync by the auto-pull job.
REPO_REPORTING="https://github.com/Lesotho-eRegister-v1/openmrs_reporting_release"

# Per-repo git refs (branch/tag/sha). The Lesotho repos have no 'main' branch;
# their v1 line lives on 'Bokang-changes'. config092 uses 'main'.
# A non-empty TARGET_REF (global override) supersedes all of these.
REF_BAHMNI_DOCKER="${EREGISTER_REF_BAHMNI_DOCKER:-Bokang-changes}"
REF_STANDARD_CONFIG="${EREGISTER_REF_STANDARD_CONFIG:-Bokang-changes}"
REF_CONFIG_092="${EREGISTER_REF_CONFIG_092:-main}"
# The three asset repos below do publish 'main'.
REF_OPENMRS_MODULES="${EREGISTER_REF_OPENMRS_MODULES:-main}"
REF_IMPL_INTERFACE="${EREGISTER_REF_IMPL_INTERFACE:-main}"
REF_OBS_FORMS="${EREGISTER_REF_OBS_FORMS:-main}"
# dhisconnector_mappings_v1 has no 'main'; its default branch is 'master'.
REF_DHIS_MAPPINGS="${EREGISTER_REF_DHIS_MAPPINGS:-master}"
# eregister_concepts_release_v1 publishes 'main'.
REF_CONCEPTS="${EREGISTER_REF_CONCEPTS:-main}"
# openmrs_reporting_release is a fork with no 'main'; its default branch is 'master'.
REF_REPORTING="${EREGISTER_REF_REPORTING:-master}"

# Derived paths (finalized in resolve_config once INSTALL_BASE is known)
V1_DIR=""             # <base>/v1
eRegister_HOME=""     # exported alias of V1_DIR, for child processes/scripts
BACKUP_DIR=""         # <base>/v1/bahmni-backup
BACKUP_SQL=""         # <base>/v1/bahmni-backup/openmrsdb_backup.sql
DONE_MARKER=""        # <base>/v1/.eregister-upgrade-complete
RESTORE_DIR=""        # <base>/v1/bahmni-docker-ls/bahmni-standard
CONCEPTS_DIR=""       # <base>/v1/eregister_concepts_release_v1
CONCEPTS_SQL=""       # <base>/v1/eregister_concepts_release_v1/<CONCEPTS_SQL_NAME>
REPORTING_DIR=""      # <base>/v1/openmrs_reporting_release
FORMS_DIR=""          # <base>/v1/clinical-obs-forms  (the JSON form exports)
FORM_IMPORT_STATE=""  # <base>/v1/.bahmni_form_import_state.json (per-form sha256+version)
FORM_IMPORT_WORKDIR="" # <base>/v1/form-import  (importErrors.txt from unattended runs)
UPGRADE_REPO_DIR=""   # <base>/v1/upgrade-to-v1  (this repo, kept current by catch-up.sh)
CONCEPT_IMPORT_STATE="" # <base>/v1/.eregister_concept_import_state (sha256 of the imported dump)
REPORTING_IMPORT_STATE="" # <base>/v1/.eregister_reporting_import_state (sha256 of the imported dump set)
DB_BACKUP_DIR=""      # <base>/v1/db-backups  (the rolling nightly dumps, 0700)

# Runtime state (for rollback) — touched as the upgrade progresses
WORKDIR=""
OS=""
ARCH=""
PKG_MGR=""
SUDO=""
DOCKER_COMPOSE=""     # "docker compose" or "docker-compose"
OLD_STACK_STOPPED="0"
UPGRADE_COMPLETE="0"
# Set to 1 when the DB backup is skipped because no old EMR container was
# running (i.e. a fresh install with nothing to migrate). Downstream steps
# (restore, verify) read this to demote their own failures to warnings.
BACKUP_SKIPPED="0"
# Set by the concept import to the pre-import dump it took, so a failure can
# point at the file that undoes it.
CONCEPTS_PREIMPORT_SQL=""
# What THIS run actually did — read by next_steps, which is printed after three
# different kinds of run and must not report work it did not do.
#   SUMMARY_MODE      upgrade | existing (see next_steps)
#   INSTALL_STAGE     the stage the marker recorded on entry: "" | migrated | complete
#   STACK_STARTED     1 once start_v1_stack has brought the stack up in this run
#   CONCEPTS_IMPORTED 1 once a dictionary has actually been loaded in this run
SUMMARY_MODE="upgrade"
INSTALL_STAGE=""
STACK_STARTED="0"
CONCEPTS_IMPORTED="0"
