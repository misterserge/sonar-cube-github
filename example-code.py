"""
Пример Python кода для демонстрации анализа SonarQube
Содержит намеренные проблемы для демонстрации возможностей
"""


def calculate_sum(a, b):
    """Простая функция сложения"""
    return a + b


def process_data(data):
    """Обработка данных с проблемами качества кода"""
    result = []
    
    # TODO: добавить валидацию входных данных
    for i in range(len(data)):  # можно использовать enumerate
        if data[i] > 0:
            result.append(data[i] * 2)
    
    return result


def unused_function():
    """Неиспользуемая функция (dead code)"""
    print("This is never called")


def complex_function(x, y, z):
    """Функция с высокой когнитивной сложностью"""
    if x > 0:
        if y > 0:
            if z > 0:
                return x + y + z
            else:
                return x + y
        else:
            if z > 0:
                return x + z
            else:
                return x
    else:
        return 0


def function_with_bugs(user_input):
    """Функция с потенциальными багами"""
    # Уязвимость: eval с пользовательским вводом
    result = eval(user_input)  # ОЧЕНЬ плохая практика!
    
    # Неиспользуемая переменная
    unused_var = "this is never used"
    
    # Дублирование кода
    if result > 100:
        print("Result is large")
        print(f"Value: {result}")
    elif result > 50:
        print("Result is medium")
        print(f"Value: {result}")
    else:
        print("Result is small")
        print(f"Value: {result}")
    
    return result


class BadExample:
    """Класс с проблемами стиля"""
    
    def __init__(self):
        pass  # пустой конструктор
    
    def method1(self, x):
        return x * 2
    
    def method1(self, x, y):  # дублирование имени метода
        return x * y


if __name__ == "__main__":
    data = [1, 2, 3, -1, 4, 5]
    result = process_data(data)
    print(f"Result: {result}")

