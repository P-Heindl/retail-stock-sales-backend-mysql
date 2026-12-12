"""Conexion a MySQL con SQLAlchemy

Las credenciales se leen en el archivo .env y nunca en el codigo.
"""
# """ para la documentacion del modulo (docstring), sirve para mostrarlo usando help()

# libreria estandar de Python:
import os

# traemos el nombre (de una funcion o clase) del modulo de la libreria indicada
# libreria de terceros:


from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL
from sqlalchemy.exc import SQLAlchemyError

# load_dotenv viene del paquete de pip y lee el archivo .env
# create_engine crea el adiministrador de conexiones
# text convierte el texto string en consulta SQL para que SQLAlchemy lo pueda ejecutar
# URL arma la direccion de conexion 
# SQLAlchemyError es la clase base de todas las excepciones de SQLAlchemy, atrapa errores de db


# lee el archivo .env y lo carga como variables 
load_dotenv()



# definimos la funcion requerida que contiene un nombre de tipo string y retorna un string
# el guion bajo _ es una convecion indicando que es una funcion privada, no se debe usar fuera de este modulo
# sirve para DB_HOST, DB_NAME, DB_USER y para DB_PASSWORD
def _requerida(nombre:str) -> str:
    """Devuelve una variable de entorno obligatoria o falla si no existe con un mensaje claro"""

    # devuelve texto
    valor = os.getenv(nombre)
    # cubre el caso de None y de una cadena vacia
    if not valor:
        # se detiene el programa y se muestra el mensaje de error
        raise RuntimeError(f"Falta la variable de entorno {nombre} en el archivo .env")
    return valor


# definimos la funcion que sirve para DB_PORT, que es un numero y no un string
def _puerto() -> int:
    """Lee DB_PORT y verifica que sea un numero."""
    # lee el valor de DB_PORT y si no existe utiliza 3306
    valor = os.getenv("DB_PORT", "3306")
    # en el caso que sea un numero, lo devuelve como int
    try:
        return int(valor)
    # en el caso que haya un error
    except ValueError:
        raise RuntimeError(f"DB_PORT debe ser un numero, no '{valor}'")

# creamos la direccion URL para la database
DATABASE_URL = URL.create(
    # definimos el nombre del driver con su dialecto (que variante de sql) 
    # y su conector (la libreria que se comunica con el servidor por la red) 
    drivername="mysql+pymysql",
    # cargamos las variables con los valores del archivo .env
    username=_requerida("DB_USER"),
    password=_requerida("DB_PASSWORD"),
    host=_requerida("DB_HOST"),
    port=_puerto(),
    database=_requerida("DB_NAME")
)

# interfaz que conecta las conexiones entre la db y los procesos de python
# fabrica y gestiona conexiones fisicas, 
# las mantiene abiertas, reutilizables y cerrandolas cuando no se usan
# pool_pre_ping verifica la validación de la conexion antes de usarla, cederla o
# renovarla, para evitar errores por deconexion o caidas del servidor
# existe un solo engine y todos los modulos que importan comparten su pool
engine = create_engine(DATABASE_URL, pool_pre_ping = True)



# definimos una funcion que verifique si la conexcion se cumplio correctamente
# devuelve true si pudo ejecutarlo
# devuelve false si hubo un error de conexion
# usamos engine.connect que toma una conexion del pool
# ejecuta una consulta simple para verificar la conexion
# y si hubo algun error (errores de db), dispara una excepcion y devuelve false
# si no hubo excepcion, devuelve true
def check_db_connection() -> bool:
    """Devuelve True si se pudo ejecutar una consulta simple en la db"""
    try: 
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
    except SQLAlchemyError:
        return False
    return True

