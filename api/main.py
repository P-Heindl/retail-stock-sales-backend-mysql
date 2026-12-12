"""API de ventas, compras y stock

Primera version: verificacion de salud y catalogo
"""


# importamos las librerias que vamos a utilizar en el main
# FastAPI construye la aplicacion y registra las rutas
# pydantic nos permite definir los modelos de datos que vamos a recibir y enviar
from fastapi import FastAPI, HTTPException, status
from fastapi.responses import RedirectResponse
from pydantic import BaseModel, Field, model_validator
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from api.db import check_db_connection, engine



# creamos la variable app, con una instancia FastAPI que guardara el titulo y su version
# nos sirve para registrar los endpoints y envia la funcion pedida a uvicorn
app = FastAPI(title="Retail Stock & Sales API", version = "0.1.0")

@app.get("/", include_in_schema=False)
def inicio():
    return RedirectResponse(url="/docs")


# creamos una clase que nos sirva para documentar las respuestas, validar y convertir los datos de la respuesta,
# no es estricto: convierte tipos compatibles
# filtrar los datos con los siguientes campos seleccionados, sirve para la seguridad y limpieza del producto
class ProductoOut(BaseModel):
    """Forma de cada producto en respuesta a GET /productos"""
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



# POST /ventas

# cremos las validaciones para las entradas de venta y sus salidas
# pydantic nos ayuda a proteger los stored procedures devolviendo un detalle de error 422
# tambien actua como primera barrera ante los errores en los archivos mysql
class VentaIn(BaseModel):
    """Datos requeridos para registrar una venta con POST /ventas."""

    # si no especifican los ids de empleado o cliente se convertiran en None (Null en mysql)
    # los ... indican que es un campo obligatorio
    # gt=0 exige un numero mayor a 0, no aceptando 0 o negativos
    id_empleado: int | None = Field(default=None, gt=0)
    id_cliente: int | None = Field(default=None, gt=0)
    id_sucursal: int = Field(..., gt=0)
    id_producto: int = Field(..., gt=0)
    cantidad: int = Field(..., gt=0)

    # aplicamos una validacion en el caso de que no haya ningun actor
    # si falla, FastAPI responde con el error 422
    @model_validator(mode="after")
    def validator_actor(self):
        if self.id_empleado is None and self.id_cliente is None:
            raise ValueError("La venta requiere al menos un id_empleado o un id_cliente")
        return self
class VentaOut(BaseModel):
    """Respuesta exitosa al registrar la venta."""

    # venta exitosa, se envia un mensaje con el id de venta
    id_venta: int
    mensaje: str

# endpoint para registrar una venta
# registramos la venta



# funcion que manejara las peticiones
# se serializa segun VentaOut y se documenta en /docs
# respuesta exitosa: 201
# sumary y description estan para registrarl en /docs
@app.post(
    "/ventas",
    response_model=VentaOut,
    status_code=status.HTTP_201_CREATED,
    summary="Registrar venta",
    description="Registra una venta llamando a sp_registrar_venta y descuenta del stock."
)

# definimos crear_venta, validandolo usando VentaIn y entregando venta ya validado
def crear_venta(venta: VentaIn):
    # sentencia de SQL para llamar a sp_registrar_venta con sus parametros y variables
    llamada_sp = text("""
        CALL sp_registrar_venta(
        :id_empleado,
        :id_cliente,
        :id_sucursal,
        :id_producto,
        :cantidad,
        @id_venta,
        @resultado,
        @mensaje
        )
    """)
    # sentencia para recuperar los valores guardados de las variables
    # se les da un alias limpio para leerlos facilmente
    leer_salida = text("""
        SELECT
        @id_venta as id_venta,
        @resultado as resultado,
        @mensaje as mensaje
        """)

    # abrimos un bloque protegido para atrapar excepciones y nos conectamos a un pool
    try:
        with engine.connect() as conn:
                    # ejecutamos la CALL de registrar venta con los valores tomados de venta (VentaIn)
                    conn.execute(
                        llamada_sp,
                        {
                            "id_empleado":venta.id_empleado,
                            "id_cliente":venta.id_cliente,
                            "id_sucursal":venta.id_sucursal,
                            "id_producto":venta.id_producto,
                            "cantidad":venta.cantidad,
                        },
                    )
                    salida= conn.execute(leer_salida).mappings().one()
    # si falla a nivel driver/SQLAlchemy, captura el error en exc
    except SQLAlchemyError as exc:
         raise HTTPException(
              status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
              detail="Error de conexion con la base de datos",
         ) from exc

    # tomamos los resultados de resultado, mensaje e id_venta
    resultado=salida["resultado"]
    mensaje=salida["mensaje"] or "Error al procesar la venta"
    id_venta = salida["id_venta"]


    # Caso exitoso, devuelve el id y el mensaje
    if resultado == 0 and id_venta is not None:
         return {"id_venta": id_venta, "mensaje": mensaje}

    # Caso fallido, devuelve el codigo correspondiente con el mensaje que corresponda
    if resultado in (-1, -3, -4, -5):
         raise HTTPException(
              status_code=status.HTTP_400_BAD_REQUEST,
              detail={"codigo": resultado, "mensaje": mensaje},
         )

    # Caso fallido con peticion valida, devuelve el codigo correspondiente con el mensaje que corresponda
    if resultado == -6:
         raise HTTPException(
              status_code=status.HTTP_409_CONFLICT,
              detail={"codigo": resultado, "mensaje": mensaje},
         )

    # Caso fallido por valor inesperado, devuelve el codigo correspondiente con el mensaje que corresponda
    raise HTTPException(
         status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
         detail={"codigo": resultado, "mensaje": mensaje},
    )
    