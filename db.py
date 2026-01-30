import psycopg2
import psycopg2.extras
def connect():
    conn = psycopg2. connect (
        dbname = 'lydia.benyahya_db' ,
        host = 'sqledu.univ-eiffel.fr',
        password = 'LYDIAswim2005!' ,
    cursor_factory = psycopg2.extras .NamedTupleCursor)
    conn.autocommit = True
    return conn





def get_db():

    return connect()
