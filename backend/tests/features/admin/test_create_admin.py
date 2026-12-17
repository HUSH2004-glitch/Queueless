from contextlib import nullcontext

from sqlalchemy import select

from app.core.security import verify_password
from app.features.auth.models import User, UserRole
from scripts.create_admin import main


def test_script_creates_one_admin_and_never_prints_password(db, capsys):
    email = " First.Admin@Example.com "
    password = "StrongAdminPass123"
    answers = iter([email])
    hidden_answers = iter([password, password])
    session_factory = lambda: nullcontext(db)

    result = main(
        session_factory=session_factory,
        input_fn=lambda _prompt: next(answers),
        password_fn=lambda _prompt: next(hidden_answers),
    )

    first_output = capsys.readouterr().out
    admin = db.scalar(
        select(User).where(User.email == "first.admin@example.com")
    )
    assert result == 0, first_output
    assert admin is not None
    assert admin.role == UserRole.ADMIN
    assert verify_password(password, admin.password_hash)
    assert password not in first_output

    result = main(
        session_factory=session_factory,
        input_fn=lambda _prompt: "first.admin@example.com",
        password_fn=lambda _prompt: password,
    )

    second_output = capsys.readouterr().out
    assert result == 1
    assert "already exists" in second_output
    assert password not in second_output
    assert db.scalar(
        select(User.id).where(User.email == "first.admin@example.com")
    ) == admin.id


def test_script_rejects_weak_admin_password_without_echoing_it(db, capsys):
    password = "weakpass"

    result = main(
        session_factory=lambda: nullcontext(db),
        input_fn=lambda _prompt: "weak@example.com",
        password_fn=lambda _prompt: password,
    )

    output = capsys.readouterr().out
    assert result == 1
    assert "letter and one number" in output
    assert password not in output
