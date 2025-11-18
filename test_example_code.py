"""
Тесты для демонстрации coverage в Python
"""
import pytest
from example_code import calculate_sum, process_data, complex_function


class TestCalculateSum:
    """Тесты функции calculate_sum"""
    
    def test_positive_numbers(self):
        """Сложение положительных чисел"""
        assert calculate_sum(2, 3) == 5
        assert calculate_sum(10, 20) == 30
    
    def test_negative_numbers(self):
        """Сложение отрицательных чисел"""
        assert calculate_sum(-1, -1) == -2
        assert calculate_sum(-5, 3) == -2
    
    def test_zero(self):
        """Сложение с нулем"""
        assert calculate_sum(0, 0) == 0
        assert calculate_sum(5, 0) == 5


class TestProcessData:
    """Тесты функции process_data"""
    
    def test_positive_values(self):
        """Обработка положительных значений"""
        result = process_data([1, 2, 3])
        assert result == [2, 4, 6]
    
    def test_mixed_values(self):
        """Обработка смешанных значений"""
        result = process_data([1, -2, 3, -4, 5])
        assert result == [2, 6, 10]
    
    def test_empty_list(self):
        """Обработка пустого списка"""
        result = process_data([])
        assert result == []


class TestComplexFunction:
    """Тесты функции complex_function"""
    
    def test_all_positive(self):
        """Все параметры положительные"""
        assert complex_function(1, 2, 3) == 6
    
    def test_mixed_values(self):
        """Смешанные значения"""
        assert complex_function(5, -1, 3) == 8
        assert complex_function(5, 2, -1) == 7
    
    def test_negative_x(self):
        """Отрицательный x"""
        assert complex_function(-1, 2, 3) == 0


if __name__ == "__main__":
    pytest.main([__file__, "-v"])

