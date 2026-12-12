"""API de ventas, compras y stock

Primera version: verificacion de salud y catalogo
"""


# importamos las librerias que vamos a utillizar en el main
# FastAPI construye la aplicacion y registra las rutas
# pydantic nos permite definir los modelos de datos que vamos a recibir y enviar
from fastapi import FastAPI, HTTPException
from fastapi.responses import RedirectResponse
from pydantic import BaseModel
from sqlalchemy import text


from api.db import check_db_connection, engine



# creamos la variable app, con una instancia FastAPI que guardara el titulo y su version
# nos sirve para reguistrar los endopoints y envia la funcion pedida a uvicorn
app = FastAPI(title="Retail Stock & Sales API", version = "0.1.0")

@app.get("/", include_in_schema=False)
def inicio():
    return RedirectResponse(url="/docs")


# creamos una clase que nos sirva para documentar las respuestas, validar y convertir los datos de la respuesta,
# no es estricto: convierte tipos compatibles
# filtrar los datos con los siguientes campos seleccionados, sirve para la seguridad y limpieza del producto
class ProductoOut(BaseModel):
    """Forma de cada producto en resupuesta a GET /productos"""
    id_producto: int
    codigo_barras: str
    nombre_producto: str
    nombre_categoria: str
    precio: float



# cuando llegue un /health, llamara a esta funcion 
# si la conexion es false, creamos una exception con un codigo y un detalle que explique la situacion
# si es true retornamos un JSON de un estado ok
# sirve para que las herramientas de monitoreo puedan consultar el estado del servidor
# @algo recibe la funcion de abajo suya y la registra como una respuesta del get
@app.get("/health")
def health():
    """Verifica que la API funcione y llegue a la base de datos"""
    if not check_db_connection():
        raise HTTPException(
            status_code = 503, detail = "No se pudo conectar a la base de datos."
        )
    return {"estado": "ok"}



# la respuesta va a ser una lista de los productos en ProductOut, validando cada elemento y armando la
# documentacion. Definiendo la funcion cada vez que se ejecuta un GET /productos
# dentro de las triples comillas ("""") en consulta se utilizara para enviarlo al SQL
# al final, abrimos una conexion al pool (se devolvera al finalizar)
# que enviara la consulta y devolvera un resultado
# .mappings() transforma cada fila del resultado en un objeto tipo mapeo
# materializa todas las filas del resultado en una lista adentro de filas
# retorna una lista con las filas donde las claves son los nombres de las columnas
# y los valores son los datos leidos por MySQL
@app.get("/productos", response_model=list[ProductoOut])
def listar_productos():
    """Catalogo de productos activos, con su categoria y precio"""
    consulta = text(
        """
        SELECT p.id_producto, p.codigo_barras, p.nombre_producto, c.nombre_categoria, p.precio
        FROM producto AS p
        JOIN categoria as c on c.id_categoria = p.categoria_id_categoria 
        WHERE p.activo = 1 
        ORDER BY c.nombre_categoria, p.nombre_producto
        """
    )
    with engine.connect() as conn:
        filas = conn.execute(consulta).mappings().all()
    return [dict(fila) for fila in filas]
