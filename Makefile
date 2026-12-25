BACKUP_DIR ?= backups

.PHONY: backup-db

# Full database backup (schema + data) as gzipped plain SQL. It is written as
# .partial and only gets its final name once complete.
backup-db:
	@set -e; umask 077; mkdir -p "$(BACKUP_DIR)"; \
	file="$(BACKUP_DIR)/hnagg-$$(date -u +%Y%m%dT%H%M%SZ).sql.gz"; \
	if [ -e "$$file" ]; then echo "$$file already exists" >&2; exit 1; fi; \
	docker compose exec -T postgres sh -c 'pg_dump -U "$$POSTGRES_USER" -d "$$POSTGRES_DB" | gzip' > "$$file.partial"; \
	docker compose exec -T postgres sh -c 'gunzip -c | tail -n 10 | grep -q "PostgreSQL database dump complete"' < "$$file.partial"; \
	mv "$$file.partial" "$$file"; \
	echo "Backup written: $$file ($$(du -h "$$file" | cut -f1))"
