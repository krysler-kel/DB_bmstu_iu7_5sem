import os
import psycopg2
from psycopg2.extras import RealDictCursor
from dotenv import load_dotenv


load_dotenv()


class DBManager:
    def __init__(self):
        self.conn = None
        self.connect()

    def connect(self):
        try:
            self.conn = psycopg2.connect(
                host=os.getenv("DB_HOST", "localhost"),
                port=os.getenv("DB_PORT", "5432"),
                dbname=os.getenv("DB_NAME", "postgres"),
                user=os.getenv("DB_USER", "postgres"),
                password=os.getenv("DB_PASSWORD", ""),
                client_encoding="UTF8",
            )
            self.conn.set_client_encoding("UTF8")
            print("Соединение установлено")
        except psycopg2.Error as e:
            print(f"Ошибка подключения к БД: {e}")
            raise

    def fetch_all(self, sql, params=None):
        """SELECT -> list[dict]."""
        try:
            with self.conn.cursor(cursor_factory=RealDictCursor) as cur:
                cur.execute(sql, params or ())
                return [dict(row) for row in cur.fetchall()]
        except psycopg2.Error as e:
            self.conn.rollback()
            raise RuntimeError(f"Ошибка SQL: {e}")

    def fetch_one(self, sql, params=None):
        """SELECT -> (dict) / None."""
        rows = self.fetch_all(sql, params)
        return rows[0] if rows else None

    def execute(self, sql, params=None):
        """UPDATE/INSERT/DELETE."""
        try:
            with self.conn.cursor() as cur:
                cur.execute(sql, params or ())
                self.conn.commit()
        except psycopg2.Error as e:
            self.conn.rollback()
            raise RuntimeError(f"Ошибка SQL: {e}")

    def call_proc(self, sql, params=None):
            try:
                with self.conn.cursor() as cur:
                    cur.execute(sql, params or ())
                    self.conn.commit()
            except psycopg2.Error as e:
                self.conn.rollback()
                raise RuntimeError(f"Ошибка SQL: {e}")

    def close(self):
        if self.conn:
            self.conn.close()
            print("Соединение закрыто")