import os
import psycopg
from psycopg.rows import dict_row
from dotenv import load_dotenv
from contextlib import contextmanager


load_dotenv()


class DBManager:
    def __init__(self):
        self.conn = None
        self.connect()

    def connect(self):
        try:
            self.conn = psycopg.connect(
                host=os.getenv("DB_HOST", "localhost"),
                port=os.getenv("DB_PORT", "5432"),
                dbname=os.getenv("DB_NAME", "postgres"),
                user=os.getenv("DB_USER", "postgres"),
                password=os.getenv("DB_PASSWORD", ""),
                client_encoding="UTF8",
                row_factory=dict_row
            )
            print("Соединение установлено")
        except psycopg.Error as e:
            print(f"Ошибка подключения к БД: {e}")
            raise

    @contextmanager
    def transaction(self):
        with self.conn.transaction():
            yield self

    def fetch_all(self, sql, params=None) -> list[dict]:
        try:
            with self.conn.cursor() as cur:
                cur.execute(sql, params if params is not None else ())
                return [dict(row) for row in cur.fetchall()]
        except psycopg.Error as e:
            # self.conn.rollback()  # psycopg откатывает транзакцию сам
            raise RuntimeError(f"Ошибка SQL: {e}") from e

    def fetch_many(self, sql, n, params=None) -> list[dict]:
        try:
            with self.conn.cursor() as cur:
                cur.execute(sql, params if params is not None else ())
                return [dict(row) for row in cur.fetchmany(n)]
        except psycopg.Error as e:
            raise RuntimeError(f"Ошибка SQL: {e}") from e

    def fetch_one(self, sql, params=None) -> dict | None:
        try:
            with self.conn.cursor() as cur:
                cur.execute(sql, params if params is not None else ())
                row = cur.fetchone()
                return dict(row) if row is not None else None
        except psycopg.Error as e:
            # self.conn.rollback()   # psycopg откатывает транзакцию сам
            raise RuntimeError(f"Ошибка SQL: {e}") from e
        
    def execute(self, sql, params=None) -> None:
        try:
            with self.conn.cursor() as cur:
                cur.execute(sql, params if params is not None else ())
        except psycopg.Error as e:
            # self.conn.rollback()   # psycopg откатывает транзакцию сам
            raise RuntimeError(f"Ошибка SQL: {e}") from e

    def close(self):
        if self.conn:
            self.conn.close()
            print("Соединение закрыто")
