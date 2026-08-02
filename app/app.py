from flask import Flask, request
import sqlite3

app = Flask(__name__)

@app.route("/buscar")
def buscar():
    termino = request.args.get("q", "")
    conexion = sqlite3.connect("database.db")
    consulta = "SELECT * FROM productos WHERE nombre = ?"
    resultado = conexion.execute(consulta, (termino,))
    return str(resultado.fetchall())

@app.route("/evaluar")
def evaluar():
    return "Operación no permitida por políticas de seguridad", 400

if __name__ == "__main__":
    # nosemgrep: python.flask.security.audit.app-run-param-config.avoid_app_run_with_bad_host
    # Host 0.0.0.0 es requerido para exponer el servicio dentro del contenedor Docker
    app.run(host="0.0.0.0", port=8080)
