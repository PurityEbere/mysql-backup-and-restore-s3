# MySQL Database Backup & Restore to AWS S3

![MySQL](https://img.shields.io/badge/MySQL-8.0+-blue)
![AWS S3](https://img.shields.io/badge/AWS-S3-orange)
![Status](https://img.shields.io/badge/Status-Complete-green)

## What This Project Is About

This project walks through how to safely set up a MySQL database, back it up to AWS S3, and restore it from a previous backup. The goal is to demonstrate real-world database management practices — specifically around security, automation, and recovery.

The one principle that runs through everything here is **least privilege** — meaning every user, whether in MySQL or AWS, only gets the exact permissions they need to do their job. Nothing more.

---

## What I Built

- A MySQL database with two tables that have a relationship between them
- Two database users, each with carefully scoped permissions
- An automated backup process that dumps, compresses and uploads to AWS S3
- A restore process that proves the backup actually works

---

## Tools Used

| Tool | Purpose |
|------|---------|
| MySQL | Database engine |
| mysqldump | Built-in MySQL backup tool |
| gzip | Compressing backup files |
| AWS S3 | Cloud storage for backups |
| AWS CLI | Uploading files to S3 from the terminal |
| AWS IAM | Managing AWS user permissions |

---

## How the Database Was Set Up

A database called `seamlessdb` was created with two tables:

- **users** — stores customer information
- **orders** — stores orders, each linked to a user via a foreign key

The foreign key relationship means every order must belong to a valid user. You cannot add an order that references a user that doesn't exist.

---

## User Permissions — Least Privilege in Practice

Two separate MySQL users were created instead of using the root account for everything.

### db_admin
Handles day-to-day database management — creating tables, inserting and updating data. Given only the permissions needed for that job on the seamlessdb database. No access to other databases. No ability to grant permissions to other users.

### db_backup
Used exclusively for taking backups. Can read data and lock tables temporarily during a backup snapshot — but cannot insert, update or delete anything.

**Why LOCK TABLES for the backup user?**
When mysqldump is reading the database, it needs tables to stay still momentarily so the snapshot is consistent. Without this, you could end up with a backup where half the data is from before a transaction and half is from after — making it unreliable. LOCK TABLES is a read-safety tool, not a write permission.

**Why no write permissions for the backup user?**
If the backup user's credentials were ever leaked or stolen, an attacker would only be able to read data — not change or destroy it. That is the whole point of least privilege.

---

## How the Backup Works

1. `mysqldump` exports the entire database into a `.sql` file using the backup user
2. The file is compressed using `gzip` — reducing the size by around 67%
3. The compressed file is uploaded to an AWS S3 bucket

Two backups were taken:
- **backup_v1** — the original clean state
- After backup_v1, some data was deliberately changed to simulate real-world drift
- **backup_v2** — reflects the modified state

Both backups were performed using the backup user — not the admin user — to validate that least privilege works in practice.

---

## Why Compress the Backups?

SQL files are plain text and compress extremely well — typically 65-95% size reduction. This saves storage costs and makes uploads and downloads faster.

The only trade-off is that you cannot restore directly from a compressed file. You must decompress it first before piping it into MySQL. For backups that sit in storage for days or weeks, that one extra step is absolutely worth the savings.

---

## How the Restore Works

1. The compressed backup is downloaded from S3
2. It is decompressed back into a `.sql` file
3. The database is dropped and recreated from scratch
4. The `.sql` file is piped into MySQL, recreating all tables and data exactly as they were

---

## How I Proved the Restore Worked

After restoring from backup_v1, four queries were run to confirm the data matched the original state — not the modified state from backup_v2:

- Row count for orders matched the original number before deletions
- Row count for users matched the original number before a fake user was added
- The email for user id 1 showed the original value, not the changed one
- Searching for the fake user returned zero rows

All four confirmed the database was restored to its exact backup_v1 state.

---

## AWS Setup — Least Privilege Applied to the Cloud Too

The same least privilege principle was applied to AWS. Instead of using the root AWS account to upload files, a separate IAM user was created with only S3 access. This means if those credentials were ever compromised, an attacker could only interact with S3 — not the entire AWS account.

---

## Issues I Hit & How I Fixed Them

**GTID errors on restore**
MySQL's GTID system (used for replication) caused errors when trying to restore the backup because the dump file included transaction history that required admin-level privileges to restore. Fixed by passing a flag to mysqldump that strips GTID data from the backup entirely — since this is a single-server setup with no replication, that data isn't needed.

**Missing privilege for foreign keys**
Creating a table with a foreign key failed because the required privilege is separate from the standard set and has to be granted explicitly. A good reminder that MySQL's permission system is very granular.

**Restoring to an empty database**
At one point a backup was taken after the database had been dropped but before data was re-inserted — resulting in an empty backup file. The fix was simple: always confirm row counts before running a backup.

**IAM user had no S3 permissions**
The AWS user was created without attaching an S3 policy, causing every upload to fail. Fixed by attaching the correct policy in the IAM Console.

---

## Lessons Learned

- Least privilege is not just a theory — it has real, practical consequences at every layer of a system
- Always verify a backup has actual content before relying on it
- Silent output after a restore command means success — no news is good news in the terminal
- AWS IAM and MySQL permissions follow the same principle — scope everything as tightly as possible
- Automating repetitive tasks like backups with scripts removes human error from the process

---

## Architecture
```
Local MySQL Database
         │
         ▼
   mysqldump (backup user only)
         │
         ▼
   gzip compression
         │
         ▼
   AWS S3 Bucket (cloud storage)
         │
         ▼
   Download & Decompress
         │
         ▼
   MySQL Restore & Verification
```
