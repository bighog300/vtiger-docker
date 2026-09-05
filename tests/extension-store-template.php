<?php
// Run inside the runtime image: php /tmp/extension-store-template.php
require '/var/www/html/vendor/autoload.php';
function vtranslate($text, $module = null) { return $text; }
set_error_handler(function ($severity, $message, $file, $line) {
    if (error_reporting() & $severity) { throw new ErrorException($message, 0, $severity, $file, $line); }
});
class TestExtension {
    public function __construct(private bool $compatible = true) {}
    public function isVtigerCompatible() { return $this->compatible; }
    public function isAlreadyExists() { return false; }
    public function get($key) {
        return ['label' => 'Test extension', 'name' => 'Test', 'id' => 1,
            'price' => 'Free', 'summary' => 'Test summary'][$key] ?? null;
    }
}
$smarty = new Smarty();
$smarty->registerPlugin('modifier', 'vtranslate', 'vtranslate');
$smarty->setCompileDir(sys_get_temp_dir());
$smarty->assign('QUALIFIED_MODULE', 'Settings:ExtensionStore');
$smarty->assign('REGISTRATION_STATUS', false);
$smarty->assign('PASSWORD_STATUS', false);
$cases = [
    'connector failure' => [['success' => false, 'message' => '<script>private upstream detail</script>'], 'Extension listings are temporarily unavailable.'],
    'empty listings' => [[], 'LBL_NO_EXTENSIONS_FOUND'],
    'compatible listing' => [[new TestExtension()], 'Test extension'],
    'incompatible listing' => [[new TestExtension(false)], 'LBL_NO_EXTENSIONS_FOUND'],
];
foreach ($cases as $name => [$listings, $expected]) {
    $smarty->assign('EXTENSIONS_LIST', $listings);
    $html = $smarty->fetch('/var/www/html/layouts/v7/modules/Settings/ExtensionStore/ExtensionModules.tpl');
    if (!str_contains($html, $expected) || str_contains($html, 'private upstream detail')) {
        throw new RuntimeException("Failed: $name");
    }
    if ($name !== 'connector failure' && str_contains($html, 'temporarily unavailable')) {
        throw new RuntimeException("Unexpected error message: $name");
    }
    echo "PASS: $name\n";
}
