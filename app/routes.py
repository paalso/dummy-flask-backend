from random import choice

from flask import Blueprint, jsonify, render_template, request
from app import db
from app.data.quotes import QUOTES
from app.models import Task

main = Blueprint("main", __name__)


@main.route("/")
def index():
    return render_template("index.html", title="Home")


@main.route("/about")
def about():
    return render_template("about.html", title="About")


@main.route("/useful-links")
def useful_links():
    return render_template("useful-links.html", title="Useful links")


@main.route("/settings")
def settings():
    print("--- Settings info ---")
    return "Check your terminal or log!"


@main.route("/api/tasks", methods=["GET", "POST"])
def tasks():
    if request.method == "GET":
        tasks = Task.query.all()
        return jsonify({"items": [{"name": t.name} for t in tasks]})

    if request.method == "POST":
        data = request.get_json()

        if not data or "name" not in data:
            return {"error": "name is required"}, 400

        task = Task(name=data["name"])
        db.session.add(task)
        db.session.commit()

        return {"id": task.id, "name": task.name}, 201


@main.route("/api/quotes/random", methods=["GET"])
def get_quotes():
    random_quote = choice(QUOTES)
    response = jsonify({"quote": random_quote})
    response.headers.add("Access-Control-Allow-Origin", "*")
    return response
