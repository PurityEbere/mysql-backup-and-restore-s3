USE seamlessdb;

CREATE TABLE users (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(150) UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT NOT NULL,
  product    VARCHAR(100) NOT NULL,
  amount     DECIMAL(10,2) NOT NULL,
  order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

INSERT INTO users (name, email) VALUES
  ('Alice Johnson','alice@example.com'),
  ('Bob Smith','bob@example.com'),
  ('Carol White','carol@example.com'),
  ('David Brown','david@example.com'),
  ('Eve Davis','eve@example.com'),
  ('Frank Miller','frank@example.com'),
  ('Grace Wilson','grace@example.com'),
  ('Hank Moore','hank@example.com'),
  ('Iris Taylor','iris@example.com'),
  ('Jack Anderson','jack@example.com');

INSERT INTO orders (user_id, product, amount) VALUES
  (1,'Laptop',1200.00),(1,'Mouse',25.00),(1,'USB Hub',40.00),
  (2,'Keyboard',75.00),(2,'Monitor',350.00),(2,'Webcam',85.00),
  (3,'Headphones',120.00),(3,'Desk Chair',450.00),(3,'Charger',35.00),
  (4,'Microphone',200.00),(4,'Laptop',1350.00),(4,'Mousepad',18.00),
  (5,'Notebook',15.00),(5,'Pen Set',12.00),(5,'Phone Stand',20.00),
  (6,'Monitor',320.00),(6,'Keyboard',90.00),(6,'Mouse',30.00),
  (7,'Laptop',1100.00),(7,'Headphones',150.00),(7,'USB Hub',45.00),
  (8,'Webcam',95.00),(8,'Desk Chair',500.00),(8,'Charger',40.00),
  (9,'Microphone',180.00),(9,'Notebook',20.00),(9,'Phone Stand',25.00),
  (10,'Monitor',380.00),(10,'Pen Set',14.00),(10,'Mousepad',22.00),
  (1,'Keyboard',80.00),(2,'Laptop',1250.00),(3,'Mouse',28.00),
  (4,'Webcam',99.00),(5,'Monitor',310.00),(6,'Charger',38.00),
  (7,'Mousepad',19.00),(8,'Notebook',17.00),(9,'Pen Set',11.00),
  (10,'Phone Stand',23.00);

