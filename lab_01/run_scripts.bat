psql -U postgres -d postgres -f "create.sql"
psql -U postgres -d postgres -f "requirements.sql"
psql -U postgres -d postgres -f "copy_data_to_db.sql"